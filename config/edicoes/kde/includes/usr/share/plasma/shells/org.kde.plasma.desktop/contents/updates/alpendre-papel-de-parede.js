// Alpendre OS: papel de parede padrão "Biblioteca mágica (dia)", o mesmo do tema Alpendre Claro (roda uma vez por usuário, no primeiro login,
// inclusive na sessão ao vivo). Depois cada um troca à vontade nas Configurações.
var todas = desktops();
for (var i = 0; i < todas.length; i++) {
    var d = todas[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/wallpapers/AlpendreBibliotecadia/");
}
