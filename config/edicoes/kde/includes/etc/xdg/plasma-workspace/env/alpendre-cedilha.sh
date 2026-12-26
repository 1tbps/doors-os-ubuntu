# Alpendre OS: ' + c = ç (e não ć) em todos os programas (Qt, GTK, Chrome, Firefox, Sublime...).
# Quem cuida das teclas mortas no Wayland lê o ~/.XCompose de cada usuário. Ele vem do
# /etc/skel para os usuários novos; aqui ele é criado também para quem já existia
# (usuários do domínio, contas criadas antes). Se a pessoa já tem um, fica o dela.
if [ -n "$HOME" ] && [ ! -e "$HOME/.XCompose" ] && [ -r /usr/share/alpendre/XCompose ]; then
  cp /usr/share/alpendre/XCompose "$HOME/.XCompose" 2>/dev/null || true
fi
