# HuseynPortScanner

HuseynPortScanner həm Python, həm də Bash dillərində yazılmış, çoxşaxəli (multi-threaded) şəbəkə port skaner alətidir. Nmap proqramının əsas funksiyalarını sürətli şəkildə yerinə yetirmək üçün dizayn edilmişdir.

## Xüsusiyyətlər
- **ASCII Art:** Alət işə düşən zaman vizual konsol loqosu təqdim edir.
- **Çoxşaxəli Struktur:** Python-da `threading`, Bash-da isə fon prosesləri vasitəsilə skan sürətləndirilir.
- **Fərqli Skan Növləri:** Sürətli skan, Tam skan, Gizli skan (Stealth), OS və Servis təyini.
- **Faylı Yazma:** Tapılan nəticələri birbaşa `scan_results.txt` faylına ixrac etmək imkanı.

## İstifadə Qaydaları

### Python Versiyası
Proqramı işə salmaq üçün terminalda aşağıdakı əmri yazın:
```bash
python HuseynPortScanner.py
```

### Bash Versiyası
Skriptə icra icazəsi verin və işə salın:
```bash
chmod +x HuseynPortScanner.sh
./HuseynPortScanner.sh
```
