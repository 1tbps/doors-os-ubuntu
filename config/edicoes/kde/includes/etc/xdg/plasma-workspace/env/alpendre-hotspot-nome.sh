# Alpendre OS: nome do hotspot Wi-Fi = nome do computador.
# Sem isso o Plasma usa o mesmo nome em todas as máquinas, e numa sala com vários
# computadores ninguém sabe qual rede é de qual. O nome continua configurável em
# Configurações do sistema > Wi-Fi e Internet > botão Configuração (engrenagem) > Hotspot.
# Só mexe no nome enquanto ele for o automático (ou o antigo "alpendre", igual em todas as
# máquinas): se a pessoa escolheu outro, fica o dela.
# Se o computador for renomeado (por exemplo ao entrar no domínio), o nome automático acompanha.
if command -v kwriteconfig6 >/dev/null 2>&1; then
  alpendre_maquina=$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null)
  if [ -n "$alpendre_maquina" ]; then
    alpendre_atual=$(kreadconfig6 --file plasma-nm --group General --key HotspotName 2>/dev/null)
    alpendre_auto=$(kreadconfig6 --file plasma-nm --group General --key AlpendreHotspotNameAuto 2>/dev/null)
    if [ -z "$alpendre_atual" ] || [ "$alpendre_atual" = alpendre ] || { [ "$alpendre_atual" = "$alpendre_auto" ] && [ "$alpendre_atual" != "$alpendre_maquina" ]; }; then
      kwriteconfig6 --file plasma-nm --group General --key HotspotName "$alpendre_maquina" 2>/dev/null || true
      kwriteconfig6 --file plasma-nm --group General --key AlpendreHotspotNameAuto "$alpendre_maquina" 2>/dev/null || true
    fi
  fi
  unset alpendre_maquina alpendre_atual alpendre_auto
fi
