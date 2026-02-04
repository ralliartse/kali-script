#!/usr/bin/env bash

# =========================
#  CONFIG
# =========================
APP_NAME="ITSEC TOOLKIT"
VERSION="1.0"

# =========================
#  LOGO ASCII
# =========================
print_logo() {
clear
cat << "EOF"
██╗████████╗███████╗███████╗ ██████╗
██║╚══██╔══╝██╔════╝██╔════╝██╔════╝
██║   ██║   ███████╗█████╗  ██║     
██║   ██║   ╚════██║██╔══╝  ██║     
██║   ██║   ███████║███████╗╚██████╗
╚═╝   ╚═╝   ╚══════╝╚══════╝ ╚═════╝

            ITSEC
EOF
}

# =========================
#  MENU
# =========================
print_menu() {
echo
echo "1) Change your password"
echo "2) Update and upgrade your system"
echo "3) Install Postman"
echo "4) Install SoapUI"
echo "5) Install OWASP ZAP"
echo "6) Install HTTPX"
echo "7) Install XSStrike"
echo "8) Install SecLists"
echo "9) Install JQ"
echo "10) Install Docker"
echo "0) Exit"
echo
}

# =========================
#  TASKS
# =========================
task_change_password() {
echo "[*] Changing password..."
sleep 1
passwd
}

task_update_and_upgrade() {
echo "[*] Updating the system..."
sudo apt update >/dev/null
echo "[*] Upgrading the system..."
sudo apt upgrade -y
}


task_install_postman() {
TMP_DIR="/tmp/postman"
POSTMAN_URL="https://dl.pstmn.io/download/latest/linux_64"

echo "[+] Downloading Postman..."
mkdir -p "$TMP_DIR"
wget "$POSTMAN_URL" -O "$TMP_DIR/Postman-linux-x64.tar.gz" >/dev/null 2>&1

echo "[+] Extracting Postman..."
tar -xzf "$TMP_DIR/Postman-linux-x64.tar.gz" -C "$TMP_DIR"

echo "[+] Installing Postman..."
sudo rm -rf /opt/postman
sudo mv "$TMP_DIR/Postman" /opt/postman

echo "[+] Creating symlink..."
sudo ln -sf /opt/postman/Postman /usr/local/bin/postman

echo "[+] Creating Postman menu entry..."
sudo tee /usr/share/applications/postman.desktop >/dev/null <<'EOF'
[Desktop Entry]
Name=Postman
Comment=API Development & Security Testing
Exec=/opt/postman/Postman
Icon=/opt/postman/app/resources/app/assets/icon.png
Terminal=false
Type=Application
Categories=Development;
EOF
sudo chmod 644 /usr/share/applications/postman.desktop
sudo update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "[+] Creating Postman desktop shortcut..."
cp /usr/share/applications/postman.desktop ~/Desktop/
chmod +x ~/Desktop/postman.desktop
gio set ~/Desktop/postman.desktop metadata::trusted true

task_check_installation postman
}

task_install_soapui() {
TMP_DIR="/tmp/soapui"
SOAPUI_VERSION="5.7.2"
SOAPUI_ICON_URL="https://www.soapui.org/favicon.svg"
SOAPUI_URL="https://dl.eviware.com/soapuios/${SOAPUI_VERSION}/SoapUI-${SOAPUI_VERSION}-linux-bin.tar.gz"

echo "[+] Downloading SoapUI..."
mkdir -p "$TMP_DIR"
wget -q "$SOAPUI_URL" -O "$TMP_DIR/soapui.tar.gz"

echo "[+] Extracting SoapUI..."
tar -xzf "$TMP_DIR/soapui.tar.gz" -C "$TMP_DIR"

echo "[+] Installing SoapUI..."
sudo rm -rf /opt/SoapUI
sudo mv "$TMP_DIR/SoapUI-${SOAPUI_VERSION}" /opt/SoapUI
wget -q "$SOAPUI_ICON_URL" -O "/opt/SoapUI/bin/soapicon.png"
echo "[+] Creating symlink..."
sudo ln -sf /opt/SoapUI/bin/soapui.sh /usr/local/bin/soapui

echo "[+] Creating SoapUI menu entry..."
sudo tee /usr/share/applications/soapui.desktop >/dev/null <<EOF
[Desktop Entry]
Name=SoapUI
Comment=API Development & Security Testing
Exec=/opt/SoapUI/bin/soapui.sh
Icon=/opt/SoapUI/bin/soapicon.png
Terminal=false
Type=Application
Categories=Development;Testing;
EOF
sudo chmod 644 /usr/share/applications/soapui.desktop
sudo update-desktop-database /usr/share/applications >/dev/null 2>&1 || true

echo "[+] Creating Desktop shortcut..."
cp /usr/share/applications/soapui.desktop ~/Desktop/
chmod +x ~/Desktop/soapui.desktop
gio set ~/Desktop/soapui.desktop metadata::trusted true

task_check_installation soapui
}

task_install_zap() {
echo "[+] Installing OWASP ZAP..."
sudo apt install -y zaproxy >/dev/null
task_check_installation zaproxy
}

task_install_httpx() {
echo "[+] Installing HTTPX..."
sudo apt install -y httpx-toolkit >/dev/null
task_check_installation httpx
}

task_install_xsstrike() {
XS_DIR="/opt/xsstrike"

if [[ -d "$XS_DIR/.git" ]]; then
  echo "[+] Updating XSStrike..."
  sudo git -C "$XS_DIR" pull --quiet
else
  echo "[+] Cloning XSStrike..."
  sudo git clone --depth 1 https://github.com/s0md3v/XSStrike "$XS_DIR"
  sudo chown -R $USER:$USER "$XS_DIR"
fi

# Create venv if missing
if [[ ! -d "$XS_DIR/venv" ]]; then
  echo "[+] Creating virtual environment..."
  python3 -m venv "$XS_DIR/venv"
fi

echo "[+] Installing/Updating dependencies..."
"$XS_DIR/venv/bin/pip" install -r "$XS_DIR/requirements.txt" >/dev/null

echo "[+] Creating shortcut..."
sudo tee /usr/local/bin/xsstrike >/dev/null <<'EOF'
#!/bin/bash
exec /opt/xsstrike/venv/bin/python /opt/xsstrike/xsstrike.py "$@"
EOF
sudo chmod +x /usr/local/bin/xsstrike

task_check_installation xsstrike
}

task_install_seclists() {
echo "[+] Installing SecLists..."
sudo apt install -y seclists >/dev/null
echo "[✓] SecLists installed."
}

task_install_jq() {
echo "[+] Installing JQ..."
sudo apt install -y jq >/dev/null
task_check_installation jq

}

task_install_docker() {
DOCKER_KEY_PATH="/etc/apt/keyrings"
echo "[+] Installing Docker dependencies..."
sudo apt install -y ca-certificates curl gnupg lsb-release > /dev/null
# 2. Add the official Docker key if missing
if [[ ! -e "$DOCKER_KEY_PATH/docker.gpg" ]]; then
  echo "[+] Adding official gpg docker key..."
  sudo mkdir -p "$DOCKER_KEY_PATH"
  curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o "$DOCKER_KEY_PATH/docker.gpg"
fi

# 3. Add the Docker repo
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/debian bookworm stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 4. Install Docker Engine, CLI, containerd and Dock Compose
echo "[+] Installing Docker..."
sudo apt update > /dev/null
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin > /dev/null

# 5. Start and activate the Docker service
sudo systemctl enable --now docker > /dev/null

task_check_installation docker
}

task_check_installation() {
if command -v "$1" >/dev/null 2>&1; then
  echo "[✓] $1 installed successfully"
  echo "[✓] $1 ready to use"
else
  echo "[✗] $1 installation failed"
  exit 1
fi
}

# =========================
#  PAUSE
# =========================
pause() {
echo
read -rp "Press the return key to go back to menu..."
}

# =========================
#  MAIN LOOP
# =========================
while true; do
    print_logo
    print_menu

    read -rp "Choice: " choice

    case "$choice" in
        1)
            task_change_password
            pause
            ;;
        2)
            task_update_and_upgrade
            pause
            ;;
        3)
            task_install_postman
            pause
            ;;
        4)
            task_install_soapui
            pause
            ;;
        5)
            task_install_zap
            pause
            ;;
        6)
            task_install_httpx
            pause
            ;;
        7)
            task_install_xsstrike
            pause
            ;;
        8)
            task_install_seclists
            pause
            ;;
        9)
            task_install_jq
            pause
            ;;
        10)
            task_install_docker
            pause
            ;;
        0)
            echo "Bye 👋"
            exit 0
            ;;
        *)
            echo "Invalid choice."
            sleep 1
            ;;
    esac
done
