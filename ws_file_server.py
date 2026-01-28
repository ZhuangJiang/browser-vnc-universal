import asyncio
import websockets
import os
import json
from pathlib import Path
import hashlib  # 新增：分片校验
import aiofiles  # 新增：异步文件写入，避免阻塞

# 配置项
FILE_DIR = "/home/vncuser/files"
Path(FILE_DIR).mkdir(exist_ok=True)
MAX_FRAME_SIZE = 10 * 1024 * 1024  # 10MB 最大帧大小
CHUNK_VALIDATE = True  # 开启分片 MD5 校验

# 存储已上传的分片信息（用于断点续传）
uploaded_chunks = {}

# 异步写入文件（核心优化：避免大文件阻塞）
async def async_write_chunk(file_path, chunk_data):
    async with aiofiles.open(file_path, "ab") as f:
        await f.write(chunk_data)

# 生成分片 MD5（用于校验）
def get_chunk_md5(chunk_data):
    return hashlib.md5(chunk_data).hexdigest()

async def handle_file_transfer(websocket):
    async for message in websocket:
        try:
            data = json.loads(message)

            # ========== 新增：断点续传 - 查询已上传分片 ==========
            if data["type"] == "check_chunks":
                filename = data["filename"]
                total_chunks = data["total_chunks"]
                # 检查临时文件是否存在
                temp_file = Path(FILE_DIR) / f".{filename}.tmp"
                exist_chunks = []
                if temp_file.exists():
                    # 按分片大小计算已上传的分片索引
                    file_size = os.path.getsize(temp_file)
                    chunk_size = data["chunk_size"]
                    exist_chunks = list(range(0, file_size // chunk_size))
                    uploaded_chunks[filename] = exist_chunks
                # 返回已上传的分片索引
                await websocket.send(json.dumps({
                    "status": "check_ok",
                    "filename": filename,
                    "exist_chunks": exist_chunks
                }))
                continue

            # ========== 原逻辑：接收元信息 ==========
            elif data["type"] == "meta":
                filename = data["filename"]
                total_chunks = data["total_chunks"]
                file_size = data["file_size"]
                temp_file = Path(FILE_DIR) / f".{filename}.tmp"
                # 若临时文件已存在且大小一致，直接标记完成（避免重复上传）
                if temp_file.exists() and os.path.getsize(temp_file) == file_size:
                    temp_file.rename(Path(FILE_DIR) / filename)
                    await websocket.send(json.dumps({
                        "status": "completed",
                        "msg": f"File {filename} already exists",
                        "filepath": str(Path(FILE_DIR) / filename)
                    }))
                    continue
                # 否则清空临时文件
                open(temp_file, "wb").close()
                uploaded_chunks[filename] = []
                await websocket.send(json.dumps({
                    "status": "meta_ok",
                    "filename": filename
                }))

            # ========== 原逻辑：接收分片（核心优化） ==========
            elif data["type"] == "chunk":
                filename = data["filename"]
                chunk_idx = data["chunk_idx"]
                chunk_data_hex = data["chunk_data"]
                total_chunks = data["total_chunks"]
                chunk_md5 = data.get("chunk_md5")  # 前端传入的分片 MD5

                temp_file = Path(FILE_DIR) / f".{filename}.tmp"
                # 1. 校验分片（可选）
                chunk_data = bytes.fromhex(chunk_data_hex)
                if CHUNK_VALIDATE and chunk_md5:
                    if get_chunk_md5(chunk_data) != chunk_md5:
                        await websocket.send(json.dumps({
                            "status": "chunk_error",
                            "chunk_idx": chunk_idx,
                            "msg": "Chunk MD5 mismatch"
                        }))
                        continue
                # 2. 异步写入分片（核心优化：非阻塞）
                await async_write_chunk(temp_file, chunk_data)
                # 3. 记录已上传分片
                uploaded_chunks[filename].append(chunk_idx)
                # 4. 检查是否所有分片都已上传
                if len(uploaded_chunks[filename]) == total_chunks:
                    final_file = Path(FILE_DIR) / filename
                    temp_file.rename(final_file)
                    del uploaded_chunks[filename]
                    await websocket.send(json.dumps({
                        "status": "completed",
                        "msg": f"File {filename} saved to {final_file}",
                        "filepath": str(final_file)
                    }))
                else:
                    # 只回复当前分片成功，前端收到后再发下一个（确认式发送）
                    await websocket.send(json.dumps({
                        "status": "chunk_ok",
                        "chunk_idx": chunk_idx
                    }))

            # ========== 原逻辑：下载文件 ==========
            elif data["type"] == "get_file":
                # 保持原逻辑不变
                filename = data["filename"]
                file_path = Path(FILE_DIR) / filename
                if not file_path.exists():
                    await websocket.send(json.dumps({
                        "status": "error",
                        "msg": "File not found"
                    }))
                    continue

                file_size = os.path.getsize(file_path)
                chunk_size = 1024 * 1024  # 1MB 分片发送
                total_chunks = (file_size + chunk_size - 1) // chunk_size

                await websocket.send(json.dumps({
                    "type": "file_meta",
                    "filename": filename,
                    "total_chunks": total_chunks,
                    "file_size": file_size
                }))

                async with aiofiles.open(file_path, "rb") as f:
                    chunk_idx = 0
                    while chunk := await f.read(chunk_size):
                        chunk_hex = chunk.hex()
                        await websocket.send(json.dumps({
                            "type": "file_chunk",
                            "filename": filename,
                            "chunk_idx": chunk_idx,
                            "chunk_data": chunk_hex,
                            "total_chunks": total_chunks
                        }))
                        chunk_idx += 1
                        # 等待前端确认（避免发送过快）
                        await asyncio.sleep(0.05)

        except Exception as e:
            await websocket.send(json.dumps({
                "status": "error",
                "msg": str(e)
            }))

async def main():
    # 核心优化：设置最大帧大小 + 心跳超时（避免长连接断开）
    async with websockets.serve(
        handle_file_transfer,
        "0.0.0.0",
        8761,
        max_size=MAX_FRAME_SIZE,
        ping_interval=30,  # 30秒发送一次心跳
        ping_timeout=60    # 60秒未响应则断开
    ):
        print(f"WebSocket file server running on ws://0.0.0.0:8761 (max frame: {MAX_FRAME_SIZE/1024/1024}MB)")
        await asyncio.Future()

if __name__ == "__main__":
    # 安装依赖：pip3 install aiofiles
    asyncio.run(main())