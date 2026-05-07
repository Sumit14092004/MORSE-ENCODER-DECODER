import socket

def start_server():
    # 0.0.0.0 tells your Mac to listen to the network, not just itself
    host =  '127.0.0.1' 
    port = 8080       

    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind((host, port))
        s.listen()
        print(f"Listening for your friend's transmission on port {port}...")
        
        conn, addr = s.accept()
        with conn:
            data = conn.recv(1024) 
            if data:
                message = data.decode('utf-8').upper()
                print(f"Incoming transmission intercepted from {addr[0]}!")
                
                with open("transmission_log.txt", "w") as file:
                    file.write(message)
                print("Data saved. Ready for Verilog hardware decoding!")

if __name__ == "__main__":
    start_server()