cd /media/jiayueru/Downloads/clash-for-linux-backup
bash start.sh
source /etc/profile.d/clash.sh
proxy_on
env | grep -E 'http_proxy|https_proxy'