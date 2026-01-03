#!/bin/bash

# Параметры авторизации (пароль сгенерируется автоматически, если не укажете свой)
USER_NAME=$(whoami)
USER_PASS=$(openssl rand -base64 12)

# 1. Обновление и установка зависимостей
sudo apt update && sudo apt upgrade -y
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs build-essential ttyd curl

# 2. Установка Gemini CLI
sudo npm install -g @google/gemini-cli

# 3. Настройка брандмауэра
sudo ufw allow 8080/tcp

# 4. Создание системного сервиса с Basic Auth
# Флаг -c позволяет задать user:password
cat <<EOF | sudo tee /etc/systemd/system/gemini-web.service
[Unit]
Description=Gemini CLI Web Interface with Auth
After=network.target

[Service]
ExecStart=/usr/bin/ttyd -p 8080 -c ${USER_NAME}:${USER_PASS} -W gemini
Restart=always
User=${USER_NAME}
Environment=PATH=/usr/bin:/usr/local/bin

[Install]
WantedBy=multi-user.target
EOF

# 5. Перезапуск сервисов
sudo systemctl daemon-reload
sudo systemctl enable gemini-web
sudo systemctl start gemini-web

# Вывод данных для входа
clear
echo "-------------------------------------------------------"
echo "УСТАНОВКА ЗАВЕРШЕНА"
echo "-------------------------------------------------------"
echo "Адрес: http://$(curl -4 -s ifconfig.me):8080"
echo "Логин: ${USER_NAME}"
echo "Пароль: ${USER_PASS}"
echo "-------------------------------------------------------"
echo "Сохраните эти данные! Пароль сгенерирован случайно."