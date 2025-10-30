import socket
import os
import hashlib
from pathlib import Path, PurePath

PORT = 65432
HOST = "127.0.0.1"
COPAIN_ID = "I79FPWSOkdMZbNSgNWmyfA"
FILE_DIR = os.path.join(os.getcwd(), "storage")



def get_files_list_from_server(host, port):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        #s.settimeout(None)
        s.connect((host, port))
        message = f"LIST_FILES {COPAIN_ID}"
        s.sendall(message.encode())
        response = b''
        while True:
            data = s.recv(1024)
            if not data: #data.endswith(b'#DONE#'):
                break
            response += data
        return response.decode().split(",")
        
def download_file_from_server(host, port, filepath):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.connect((host, port))
        message = f"DOWNLOAD {COPAIN_ID} {filepath}"
        s.sendall(message.encode())
        Path(os.path.join(FILE_DIR, os.path.split(filepath)[0])).mkdir(parents=True, exist_ok=True)
        with open(os.path.join(FILE_DIR, filepath), "wb") as f:
            while True:
                data = s.recv(1024)
                if not data:
                    break
                f.write(data)
        return
    
def check_file_changed_on_server(host, port, filepath):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.connect((host, port))
        file_hash = get_file_hash(os.path.join(FILE_DIR, filepath))
        message = f"FILE_CHANGED {COPAIN_ID} {filepath} {file_hash}"
        s.sendall(message.encode())
        response = s.recv(1024)
        return response.decode() == "TRUE"
    
def get_file_hash(filepath):
    hash = hashlib.sha256()
    with open(filepath, "rb") as f:
        while True:
            data = f.read(1024)
            if not data:
                break
            hash.update(data)
    return hash.hexdigest()
    
def sync_files():
    
    # Get list of local files
    local_files  = []
    for root, dirs, files in os.walk(FILE_DIR):
        for file in files:
            # append files with relative path from FILE_DIR
            local_files.append(os.path.join(root.split(FILE_DIR+"\\")[1], file))
        
    # Get list of server files for this COPAIN
    server_files = get_files_list_from_server(HOST, PORT)
    
    
    files_removed_server_side = set(local_files)  - set(local_files).intersection(set(server_files))
    files_added_server_side   = set(server_files) - set(local_files).intersection(set(server_files))
    files_in_common           = set(local_files).intersection(set(server_files))

    for file_to_delete in files_removed_server_side:
        print(f"file {file_to_delete} does not exist on server. Deleting...")
        os.remove(os.path.join(FILE_DIR, file_to_delete))
        print("Done.")
        
    for file_to_download in files_added_server_side:
        print(f"file {file_to_download} does not exist locally. Downloading...")
        download_file_from_server(HOST, PORT, file_to_download)
        print("Done.")
    
    for file_to_update in files_in_common:
        if  check_file_changed_on_server(HOST,PORT, file_to_update):
            print(f"file {file_to_update} has changed on server. Downloading...")
            os.remove(os.path.join(FILE_DIR, file_to_update))
            download_file_from_server(HOST, PORT, file_to_update)
            print("Done.")


