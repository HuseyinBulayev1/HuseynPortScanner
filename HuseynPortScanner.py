import socket
import sys
import threading
import time
import random
from queue import Queue

logo = """
██╗  ██╗██╗   ██╗███████╗███████╗██╗   ██╗███╗   ██╗
██║  ██║██║   ██║██╔════╝██╔════╝╚██╗ ██╔╝████╗  ██║
███████║██║   ██║███████╗█████╗   ╚████╔╝ ██╔██╗ ██║
██╔══██║██║   ██║╚════██║██╔══╝    ╚██╔╝  ██║╚██╗██║
██║  ██║╚██████╔╝███████║███████╗   ██║   ██║ ╚████║
╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚══════╝   ╚═╝   ╚═╝  ╚═══╝
██████╗  ██████╗ ██████╗ ████████╗██████╗  ██████╗ ██████╗ 
██╔══██╗██╔═══██╗██╔══██╗╚══██╔══╝██╔══██╗██╔════╝██╔══██╗
██████╔╝██║   ██║██████╔╝   ██║   ██████╔╝██║     ██████╔╝
██╔═══╝ ██║   ██║██╔══██╗   ██║   ██╔══██╗██║     ██╔══██╗
██║     ╚██████╔╝██║  ██║   ██║   ██║  ██║╚██████╗██║  ██║
╚═╝      ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝
============================================================
"""

print(logo)
host = input("Hedef IP / Domain daxil edin: ")
try:
    target_ip = socket.gethostbyname(host)
except socket.gaierror:
    print("\nXeta: Sef host adi.")
    input("\nCixmaq ucun Enter basin...")
    sys.exit()

print("\n=== ANA MENU ===")
print("1. Fast Scan (Top 100 populyar port)")
print("2. All Ports Scan (1-65535 arasi butun portlar)")
print("3. No Ping Scan (Birbasa skan - Nmap -Pn)")
print("4. Service & Version Detection (Banner Grabbing)")
print("5. OS Detection (Sistem teyini)")
print("6. Stealth Scan Mode (Gizli ve yavas skan)")
print("7. Custom Scan (Xusususi port araligi)")
print("8. Exit (Cixis)")

choice = input("\nSeciminizi edin (1-8): ")

ports = []
scan_mode = "normal"
stealth_delay = 0

fast_ports = [21, 22, 23, 25, 53, 80, 110, 135, 139, 143, 443, 445, 993, 995, 1723, 3306, 3389, 5900, 8080, 8443] + list(range(1, 100))
fast_ports = list(set(fast_ports))

if choice == "1":
    ports = fast_ports
elif choice == "2":
    ports = list(range(1, 65536))
elif choice in ["3", "4", "5"]:
    ports = fast_ports
    if choice == "4":
        scan_mode = "version"
    elif choice == "5":
        scan_mode = "os"
elif choice == "6":
    ports = fast_ports
    scan_mode = "stealth"
    stealth_delay = 1.5
elif choice == "7":
    p_range = input("Port araligini daxil edin (Meselen: 1-1024): ")
    try:
        start, end = map(int, p_range.split("-"))
        ports = list(range(start, end + 1))
    except ValueError:
        print("\nXeta: Sef format.")
        input("\nCixmaq ucun Enter basin...")
        sys.exit()
else:
    sys.exit()

print(f"\nHedef IP: {target_ip}")
print("Skan basladi, zohmet olmasa gozleyin...\n")

start_time = time.time()
open_ports = []
port_details = {}

def get_banner(s):
    try:
        s.sendall(b"Hello\r\n")
        return s.recv(1024).decode().strip()
    except:
        return "Bilinmeyen Servis"

def scan_worker(q):
    while not q.empty():
        port = q.get()
        if scan_mode == "stealth":
            time.sleep(random.uniform(0.5, stealth_delay))
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(1.5)
        result = s.connect_ex((target_ip, port))
        if result == 0:
            open_ports.append(port)
            if scan_mode == "version":
                banner = get_banner(s)
                port_details[port] = banner
                print(f"[+] Port {port} OPEN - {banner}")
            else:
                print(f"[+] Port {port} OPEN")
        s.close()
        q.task_done()

q = Queue()
for port in ports:
    q.put(port)

threads = []
thread_count = 100 if scan_mode != "stealth" else 2

for _ in range(min(thread_count, len(ports))):
    t = threading.Thread(target=scan_worker, args=(q,))
    t.daemon = True
    t.start()
    threads.append(t)

try:
    for t in threads:
        t.join()
except KeyboardInterrupt:
    print("\nSkan istifadeci terefinden dayandirildi.")

end_time = time.time()
duration = round(end_time - start_time, 2)

print("\n" + "="*40)
print(f"Skan tamamlandi: {target_ip}")
print(f"Tapilan aciq port sayi: {len(open_ports)}")
if open_ports:
    print(f"Aciq portlar: {open_ports}")
if scan_mode == "os":
    if 22 in open_ports or 80 in open_ports:
        print("Texmini OS: Linux/Unix (Aktiv port davranisina esasen)")
    elif 445 in open_ports or 3389 in open_ports:
        print("Texmini OS: Windows (Aktiv port davranisina esasen)")
    else:
        print("Texmini OS: Teqyin edile bilmedi (Kifayet qeder aciq port tapilmadi)")
print(f"Umumi kecen vaxt: {duration} saniye")
print("="*40)

save = input("\nNeticeleri 'scan_results.txt' faylina qeyd etmek isteyirsiniz? (y/n): ")
if save.lower() == 'y':
    with open("scan_results.txt", "w") as f:
        f.write(f"HuseynPortScanner Neticeleri\nHedef: {target_ip}\nAciq Portlar: {open_ports}\nVaxt: {duration} san\n")
    print("Neticeler 'scan_results.txt' faylina yazildi.")

input("\nCixmaq ucun Enter basin...")
