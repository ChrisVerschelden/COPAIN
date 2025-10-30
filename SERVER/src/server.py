import socket
import os
import threading
import configparser
import logging
import sys
import hashlib

HOST = "127.0.0.1"
PORT = 65432

FILE_DIR = os.path.join(os.getcwd(), "storage")

sessions = {}
# {'copain_id': {'address': address, 'sock': sock}}

mutex = threading.Lock()  # Mutex to lock rename and connect
write_mutex = threading.Lock()  # Mutex to lock the logging-writting

def start_server(host="127.0.0.1", port="65432"):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind((host, port))
        s.listen()
        print(f"Server listening on {host}:{port}")
        conn, addr = s.accept()
        with conn:
            print(f"Connected by {addr}")
            while True:
                data = conn.recv(1024)
                if not data:
                    break
                print(f"Received: {data.decode()}")
                conn.sendall(data)
                
def session_handler(sock_s, addr_s):
    '''Main function used to control every message sent by a COPAIN client'''
    print("waw")
    while True:
        try:
            data = sock_s.recv(1024)
            print(data)
            with write_mutex:
                logging.info("Received " + data.decode() + " from " + str(addr_s[0]))
                print("Received " + data.decode() + " from " + str(addr_s[0]))

        except Exception as e:
            print(e)
            sock_s.shutdown(socket.SHUT_RDWR)
            sock_s.close()
            return

        message = data.decode()
        stripped = message.split(" ")
        command = stripped[0]
        
        if command == "UPLOAD":
            # Handle UPLOAD command
            pass
        elif command == "DOWNLOAD":
            # Handle DOWNLOAD command
            copain_id = stripped[1]
            file_location = " ".join(stripped[2:])
            serve_file(sock_s, copain_id, file_location)
            return
        elif command == "FILE_CHANGED":
            # Handle FILE_CHANGED command
            copain_id = stripped[1]
            file_location = " ".join(stripped[2:-1])
            file_hash = stripped[-1]
            file_hash_has_changed(sock_s, copain_id, file_location, file_hash)
            return
        elif command == "LIST_FILES":
            # Handle LIST_FILES command
            copain_id = stripped[1]
            list_all_stored_files(sock_s, copain_id)
            return
        elif command == "LIST_SESSIONS":
            # Handle LIST_SESSIONS command
            list_sessions(sock_s)
            return
        else:
            with write_mutex:
                logging.info("Unknown command " + command + " from " + str(addr_s[0]))
            sock_s.sendall("ERROR Unknown command".encode())

def list_sessions():
    '''Return the list of all currently connected sessions'''
    for copain_id in sessions.keys():
        total += copain_id + " "
    total = total[:-1]
    return total

def file_hash_has_changed(sock, copain_id, file_location, client_file_hash):
    '''Compare the hash of the stored file with the hash sent by the client'''
    file_to_check = os.path.join(FILE_DIR, copain_id, file_location)
    server_file_hash = get_file_hash(file_to_check)
    
    if server_file_hash != client_file_hash:
        sock.sendall("TRUE".encode())
    else:
        sock.sendall("FALSE".encode())    
        
def get_file_hash(filepath):
    hash = hashlib.sha256()
    with open(filepath, "rb") as f:
        while True:
            data = f.read(1024)
            if not data:
                break
            hash.update(data)
    return hash.hexdigest()

def list_all_stored_files(sock, copain_id):
    print(copain_id)
    file_directory_path = os.path.join(FILE_DIR, copain_id)
    print(file_directory_path)
    # list all files in directory and sub directories
    files_list = []
    for root, dirs, files in os.walk(file_directory_path):
        for file in files:
            files_list.append(os.path.join(root.split(f"{copain_id}\\")[1], file))
            print(os.path.join(root.split(f"{copain_id}\\")[1], file))
    sock.sendall(",".join(files_list).encode())
    sock.shutdown(socket.SHUT_RDWR)
    sock.close()
    return

def serve_file(sock, copain_id, file):
    '''Send the requested file to the client'''
    file_to_serve = os.path.join(FILE_DIR, copain_id, file)
    with open(file_to_serve, "rb") as f:
        while True:
            data = f.read(1024)
            if not data:
                break
            sock.sendall(data)
    sock.shutdown(socket.SHUT_RDWR)
    sock.close()
    return















# Read configuration file
config = configparser.ConfigParser()
config.read('server.conf')
port = int(config['params']['port'])
log_file = config['params']['log_file']

# Configure logging
logging.basicConfig(
    filename=log_file, 
    filemode="w", 
    format='%(asctime)s: %(message)s', 
    datefmt="%Y/%m/%d %H:%M:%S", 
    level=logging.INFO)

# Create server socket
sock_local = socket.socket()
ip = socket.gethostbyname(socket.gethostname())
#ip = "127.0.0.1"
sock_local.bind((ip, port))
sock_local.listen(4)
print(f"Server listening on {ip}:{port}")

logging.info("Server started")
logging.info("Listen on : {str(port)}")



# Main server loop
while True:
    try:
        sock_client, adr_client = sock_local.accept()
        threading.Thread(target=session_handler, args=(sock_client, adr_client)).start()
    except KeyboardInterrupt:
        break
sock_local.shutdown(socket.SHUT_RDWR)
for t in threading.enumerate():
    if t != threading.main_thread(): t.join()
sys.exit(0)