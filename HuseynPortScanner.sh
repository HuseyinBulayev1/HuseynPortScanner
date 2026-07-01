#!/bin/bash

clear
logo="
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
"
echo "$logo"

read -p "Hedef IP / Domain daxil edin: " host
if [ -z "$host" ]; then
    echo "Xeta: Bos buraxila bilmez."
    read -p "Cixmaq ucun Enter basin..."
    exit 1
fi

target_ip=$(getent hosts "$host" | awk '{ print $1 }' | head -n 1)
if [ -z "$target_ip" ]; then
    echo "Xeta: IP tapilmadi."
    read -p "Cixmaq ucun Enter basin..."
    exit 1
fi

echo -e "\n=== HUSEYN PORTSCANNER ANA MENU ==="
echo "1. Fast Scan (Top 100 populyar port)"
echo "2. All Ports Scan (1-65535 arasi butun portlar)"
echo "3. No Ping Scan (Birbasa skan - Nmap -Pn)"
echo "4. Service & Version Detection (Banner Grabbing)"
echo "5. OS Detection (Sistem teyini)"
echo "6. Stealth Scan Mode (Gizli ve yavas skan)"
echo "7. Custom Scan (Xusususi port araligi)"
echo "8. Exit (Cixis)"
echo "==================================="
read -p "Seciminizi edin (1-8): " choice

ports=()
fast_ports=(20 21 22 23 25 53 80 110 135 139 143 443 445 1433 1521 3306 3389 5432 8080 8443)

if [ "$choice" -eq 1 ] || [ "$choice" -eq 3 ] || [ "$choice" -eq 4 ] || [ "$choice" -eq 5 ]; then
    ports=("${fast_ports[@]}")
elif [ "$choice" -eq 2 ]; then
    ports=($(seq 1 65535))
elif [ "$choice" -eq 6 ]; then
    ports=("${fast_ports[@]}")
elif [ "$choice" -eq 7 ]; then
    read -p "Port araligini daxil edin (Meselen: 1 1024): " start end
    ports=($(seq $start $end))
else
    exit 0
fi

echo -e "\nHedef IP: $target_ip"
echo -e "Skan basladi, zehmet olmasa gozleyin...\n"
start_time=$(date +%s)
open_ports=()

scan_port() {
    local port=$1
    if (timeout 1.5 bash -c "echo > /dev/tcp/$target_ip/$port") >/dev/null 2>&1; then
        if [ "$choice" -eq 4 ]; then
            local banner=$(timeout 2 bash -c "exec 3<>/dev/tcp/$target_ip/$port; echo -e 'Hello\r\n' >&3; head -n 1 <&3" 2>/dev/null | tr -d '\r\n')
            if [ -z "$banner" ]; then banner="Bilinmeyen Servis"; fi
            echo "[+] Port $port OPEN - $banner"
        else
            echo "[+] Port $port OPEN"
        fi
        echo "$port" >> .tmp_ports
    fi
}

rm -f .tmp_ports
touch .tmp_ports

count=0
for port in "${ports[@]}"; do
    if [ "$choice" -eq 6 ]; then
        sleep 1.5
    fi
    scan_port "$port" &
    count=$((count+1))
    if [ $((count % 150)) -eq 0 ]; then
        wait
    fi
done
wait

if [ -f .tmp_ports ]; then
    while rline= read -r line; do
        open_ports+=("$line")
    done < .tmp_ports
    rm -f .tmp_ports
fi

end_time=$(date +%s)
duration=$((end_time - start_time))

echo -e "\n========================================"
echo "Skan tamamlandi: $target_ip"
echo "Tapilan aciq port sayi: ${#open_ports[@]}"
if [ ${#open_ports[@]} -gt 0 ]; then
    echo "Aciq portlar: ${open_ports[*]}"
fi

if [ "$choice" -eq 5 ]; then
    if [[ " ${open_ports[*]} " =~ " 22 " ]] || [[ " ${open_ports[*]} " =~ " 80 " ]]; then
        echo "Texmini OS: Linux/Unix (Aktiv port davranisina esasen)"
    elif [[ " ${open_ports[*]} " =~ " 445 " ]] || [[ " ${open_ports[*]} " =~ " 3389 " ]]; then
        echo "Texmini OS: Windows (Aktiv port davranisina esasen)"
    else
        echo "Texmini OS: Teqyin edile bilmedi (Kifayet qeder aciq port tapilmadi)"
    fi
fi
echo "Umumi kecen vaxt: $duration saniye"
echo "========================================"

read -p "Neticeleri 'scan_results.txt' faylina qeyd etmek isteyirsiniz? (y/n): " save
if [ "$save" == "y" ] || [ "$save" == "Y" ]; then
    echo -e "HuseynPortScanner Neticeleri\nHedef: $target_ip\nAciq Portlar: ${open_ports[*]}\nVaxt: $duration san\n" > scan_results.txt
    echo "Neticeler 'scan_results.txt' faylina yazildi."
fi

read -p "Cixmaq ucun Enter basin..."
