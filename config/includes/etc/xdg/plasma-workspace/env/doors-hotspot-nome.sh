# Doors OS: nome do hotspot Wi-Fi = nome do computador.
# Sem isso o Plasma usa o mesmo nome em todas as máquinas, e numa sala com vários
# computadores ninguém sabe qual rede é de qual. O nome continua configurável em
# Configurações do sistema > Wi-Fi e Internet > botão Configuração (engrenagem) > Hotspot.
# Só mexe no nome enquanto ele for o automático (ou o antigo "doors", igual em todas as
# máquinas): se a pessoa escolheu outro, fica o dela.
# Se o computador for renomeado (por exemplo ao entrar no domínio), o nome automático acompanha.
if command -v kwriteconfig6 >/dev/null 2>&1; then
  doors_maquina=$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null)
  if [ -n "$doors_maquina" ]; then
    doors_atual=$(kreadconfig6 --file plasma-nm --group General --key HotspotName 2>/dev/null)
    doors_auto=$(kreadconfig6 --file plasma-nm --group General --key DoorsHotspotNameAuto 2>/dev/null)
    if [ -z "$doors_atual" ] || [ "$doors_atual" = doors ] || { [ "$doors_atual" = "$doors_auto" ] && [ "$doors_atual" != "$doors_maquina" ]; }; then
      kwriteconfig6 --file plasma-nm --group General --key HotspotName "$doors_maquina" 2>/dev/null || true
      kwriteconfig6 --file plasma-nm --group General --key DoorsHotspotNameAuto "$doors_maquina" 2>/dev/null || true
    fi
  fi
  unset doors_maquina doors_atual doors_auto
fi
