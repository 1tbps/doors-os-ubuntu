// Doors OS: painel padrão (vai para o layout dos Global Themes Doors Claro/Escuro).
// Menu Kickoff, apps fixados, bandeja e relógio. Painel translúcido, sem sombra.
var painel = new Panel;
painel.location = "bottom";
painel.height = 2 * Math.ceil(gridUnit * 2.5 / 2);
painel.opacity = 2; // 2 = Translúcido
painel.addWidget("org.kde.plasma.kickoff");
var tarefas = painel.addWidget("org.kde.plasma.icontasks");
tarefas.currentConfigGroup = ["General"];
tarefas.writeConfig("launchers", [
  "applications:org.kde.dolphin.desktop",
  "applications:google-chrome.desktop",
  "applications:firefox.desktop",
  "applications:sublime_text.desktop",
  "applications:systemsettings.desktop",
  "applications:org.kde.konsole.desktop"
]);
painel.addWidget("org.kde.plasma.marginsseparator");
painel.addWidget("org.kde.plasma.systemtray");
painel.addWidget("org.kde.plasma.digitalclock");
painel.addWidget("org.kde.plasma.showdesktop");

// Área de trabalho: papel de parede "Colina ensolarada" e etiqueta do computador
var mesa = desktops()[0];
mesa.wallpaperPlugin = "org.kde.image";
mesa.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
mesa.writeConfig("Image", "file:///usr/share/wallpapers/Doors-ColinaEnsolarada/");
