FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# -------------------------------------------------
# Base packages + SSH
# -------------------------------------------------
RUN apt update && apt install -y \
    openssh-server sudo passwd \
    net-tools iputils-ping netcat-openbsd nano htop \
    && mkdir /var/run/sshd

# -------------------------------------------------
# Root password
# -------------------------------------------------
RUN echo "root:LinuxUnfiltered@2025" | chpasswd

# -------------------------------------------------
# SSH configuration
# -------------------------------------------------
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config \
 && sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config \
 && sed -i 's/#PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config \
 && sed -i 's/#UsePAM yes/UsePAM yes/' /etc/ssh/sshd_config

# -------------------------------------------------
# Disable Ubuntu login noise
# -------------------------------------------------
RUN sed -i 's/^session.*pam_motd.so/#&/' /etc/pam.d/sshd \
 && sed -i 's/^session.*pam_lastlog.so/#&/' /etc/pam.d/sshd \
 && rm -f /etc/motd \
 && rm -rf /etc/update-motd.d/*

# -------------------------------------------------
# Students group + limited sudo
# -------------------------------------------------
RUN groupadd students \
 && echo "%students ALL=(root) NOPASSWD:/usr/bin/apt,/usr/bin/apt-get" > /etc/sudoers.d/students \
 && chmod 440 /etc/sudoers.d/students

# -------------------------------------------------
# Security hygiene
# -------------------------------------------------
RUN chmod 700 /root \
 && chmod 755 /home

# -------------------------------------------------
# Welcome Screen (Fixed with Heredoc)
# -------------------------------------------------
RUN echo '#!/bin/bash\n\
clear\n\
echo -e "\033[1;36m"\n\
cat << "EOF"\n\
    __    _____   ____  ___  __    __  __      _____ ____                     __\n\
   / /   /  _/ | / / / / / |/ /   / / / /___  / __(_) / /____  ________  ____/ /\n\
  / /    / //  |/ / / / /|   /   / / / / __ \/ /_/ / / __/ _ \/ ___/ _ \/ __  /\n\
 / /____/ // /|  / /_/ //   |   / /_/ / / / / __/ / / /_/  __/ /  /  __/ /_/ /\n\
/_____/___/_/ |_/\____//_/|_|   \____/_/ /_/_/ /_/_/\__/\___/_/   \___/\__,_/\n\
EOF\n\
echo -e "\033[0m"\n\
echo -e "\033[1;33mLinux Unfiltered\033[0m"\n\
echo "Workshop by Govind S R"\n\
echo "TinkerHub LBS"\n\
echo ""\n\
echo -e "\033[1;32mSession Info\033[0m"\n\
echo "Login Time : $(date)"\n\
echo "User       : $(whoami)"\n\
echo "Host       : $(hostname)"\n\
echo ""\n\
echo -e "\033[1;31mSession Rules\033[0m"\n\
echo "1. This system is isolated and monitored."\n\
echo "2. Do not attempt to access other users."\n\
echo "3. Use sudo ONLY for apt install."\n\
echo "4. This environment will be destroyed after the workshop."\n\
echo ""\n\
echo -e "\033[1;34mQuick Start\033[0m"\n\
echo -e "Type \033[1;33mhelp\033[0m to begin."\n\
' > /etc/profile.d/welcome.sh && chmod +x /etc/profile.d/welcome.sh

# -------------------------------------------------
# Help command
# -------------------------------------------------
RUN echo '#!/bin/bash\n\
echo "=== Linux Unfiltered : Quick Commands ==="\n\
echo ""\n\
echo "pwd        -> show current directory"\n\
echo "ls         -> list files"\n\
echo "cd <dir>   -> change directory"\n\
echo "touch f    -> create file"\n\
echo "mkdir d    -> create directory"\n\
echo "rm f       -> delete file"\n\
echo "nano f     -> edit file"\n\
echo "ip a       -> show IP address"\n\
echo "ping x     -> test connectivity"\n\
echo "ss -tuln   -> show open ports"\n\
echo "nc -l 5000 -> listen"\n\
echo "nc IP 5000 -> connect"\n\
echo "sudo apt install <pkg>"\n\
' > /usr/local/bin/help && chmod +x /usr/local/bin/help

EXPOSE 22
CMD ["/usr/sbin/sshd","-D"]