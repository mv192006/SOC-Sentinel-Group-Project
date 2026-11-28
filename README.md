# SOC Sentinel
## Embedded Linux Network Security Monitoring and Intrusion Detection System

SOC Sentinel is a passive network monitoring and intrusion detection project.
It captures IP packets, analyzes network traffic, stores traffic and alerts in
SQLite, and displays monitoring information through a FastAPI dashboard.

### 1. Requirements

- Ubuntu Linux
- Python 3
- pip and Python virtual environment support
- Network interface with an active connection
- Administrator access for packet-capture service setup

### 2. Install system dependencies

Open a terminal in the extracted project directory and run:

    sudo apt update
    sudo apt install python3 python3-pip python3-venv libpcap-dev tcpdump unzip

### 3. Create the Python environment

    python3 -m venv .venv
    source .venv/bin/activate
    pip install --upgrade pip
    pip install -r requirements.txt

### 4. Configure the network interface

Find the available network interfaces:

    ip -br link

Open the capture configuration:

    nano app/capture.py

Find the line:

    INTERFACE = "wlo1"

Replace `wlo1` with the interface name on your computer.
Save with Ctrl+O, Enter, then exit with Ctrl+X.

The capture program also needs an IPv4 address on the selected interface.

### 5. Start the dashboard

From the project directory, activate the virtual environment if it is not
already active, then run:

    .venv/bin/python -m uvicorn app.main:app --host 127.0.0.1 --port 8000

Open this address in a browser on the same computer:

    http://127.0.0.1:8000

Health check:

    http://127.0.0.1:8000/health

### 6. Start packet capture

Packet capture requires raw-network permissions. The recommended method is
to use the supplied systemd service template in the `systemd` directory.

Edit the template and replace:
- YOUR_LINUX_USERNAME with your Linux username
- /home/YOUR_LINUX_USERNAME/embedded-ids with the actual project path

Then install the service:

    sudo cp systemd/embedded-ids-capture.service.example /etc/systemd/system/embedded-ids-capture.service
    sudo systemctl daemon-reload
    sudo systemctl enable --now embedded-ids-capture.service

Check its status:

    sudo systemctl status embedded-ids-capture.service

View capture logs:

    sudo journalctl -u embedded-ids-capture.service -f

### 7. Database

The application creates its SQLite database automatically at:

    data/traffic.db

The database is created locally on first startup. This package intentionally
does not include the developer's captured traffic or historical database.

### 8. Project structure

    SOC-Sentinel-Group-Project/
    ├── app/
    │   ├── capture.py
    │   ├── database.py
    │   ├── detector.py
    │   └── main.py
    ├── dashboard/
    │   ├── index.html
    │   ├── app.js
    │   └── style.css
    ├── scripts/
    ├── systemd/
    ├── tests/
    ├── requirements.txt
    └── README.md

### 9. Deploying to Render

This project is pre-configured for one-click deployment on [Render](https://render.com).

1. Log in to [Render Dashboard](https://dashboard.render.com).
2. Click **New +** → **Web Service**.
3. Select your repository: `mv192006/SOC-Sentinel-Group-Project`.
4. Configure the following settings:
   - **Name**: `soc-sentinel`
   - **Environment**: `Python`
   - **Build Command**: `pip install -r requirements.txt`
   - **Start Command**: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
   - **Plan**: `Free`
5. Click **Create Web Service**.

Alternatively, Render will automatically pick up the included `render.yaml` Blueprint specification.

### 10. Important notes

- Use only networks and devices you are authorized to monitor.
- SOC Sentinel is designed for passive monitoring; it does not automatically
  block network traffic.
- Interface names differ between computers. Configure the correct interface
  before starting packet capture.
- Keep the dashboard bound to 127.0.0.1 locally unless you intentionally configure
  and secure remote access.
