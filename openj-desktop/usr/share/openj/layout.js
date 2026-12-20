// OpenJ: barra de tarefas estilo Windows (Iniciar à esquerda, relógio e bandeja à direita)
var antigos = panels();
for (var i = 0; i < antigos.length; i++) {
    antigos[i].remove();
}

var painel = new Panel();
painel.location = "bottom";
painel.height = 44;
painel.hiding = "none";

var iniciar = painel.addWidget("org.kde.plasma.kickoff");
iniciar.currentConfigGroup = ["General"];
iniciar.writeConfig("icon", "openj");

var tarefas = painel.addWidget("org.kde.plasma.icontasks");
tarefas.currentConfigGroup = ["General"];
tarefas.writeConfig("launchers",
    "applications:org.kde.dolphin.desktop," +
    "applications:google-chrome.desktop," +
    "applications:openj-noticias.desktop," +
    "applications:systemsettings.desktop," +
    "applications:openj-prompt.desktop");

painel.addWidget("org.kde.plasma.marginsseparator");
painel.addWidget("org.kde.plasma.systemtray");

var relogio = painel.addWidget("org.kde.plasma.digitalclock");
relogio.currentConfigGroup = ["Appearance"];
relogio.writeConfig("showDate", true);
relogio.writeConfig("dateFormat", "shortDate");
relogio.writeConfig("dateDisplayFormat", "BelowTime");
relogio.writeConfig("use24hFormat", 2);

painel.addWidget("org.kde.plasma.showdesktop");

var areas = desktops();
for (var j = 0; j < areas.length; j++) {
    var d = areas[j];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file:///usr/share/openj/openj-wallpaper.png");
}
