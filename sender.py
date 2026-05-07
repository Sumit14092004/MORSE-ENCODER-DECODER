import socket

def send_message():
    # UPDATE THIS IP ADDRESS BASED ON YOUR DEMO METHOD
    host = '127.0.0.1' 
    port = 8080            

    message = input("Enter the secret message to transmit: ")

    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        try:
            s.connect((host, port))
            s.sendall(message.encode('utf-8'))
            print("Message fired across the network successfully!")
        except ConnectionRefusedError:
            print("Error: Could not connect. Is the receiver running? Is the IP correct?")
        except TimeoutError:
            print("Error: Connection timed out. A firewall or AP isolation is blocking the transmission.")

if __name__ == "__main__":
    send_message()