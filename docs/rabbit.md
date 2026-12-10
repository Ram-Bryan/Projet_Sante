sudo rabbitmq-plugins enable rabbitmq_management

sudo rabbitmqctl add_user qr_user VotreMotDePasseFort
sudo rabbitmqctl set_user_tags qr_user administrator
sudo rabbitmqctl set_permissions -p / qr_user ".*" ".*" ".*"