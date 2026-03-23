#!/bin/bash
printf "Pulling latest n8n image\n"
docker pull docker.n8n.io/n8nio/n8n
sudo docker compose pull
read -p $'Latest image pulled, proceed to restart n8n down? y/n\n' restartn8n
if [[ "$restartn8n" == "y" ]] then
       	sudo docker compose down
	sudo docker compose up -d
fi
printf "Current running containers\n"
sudo docker ps
