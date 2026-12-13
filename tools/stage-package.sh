#!/usr/bin/env bash
set -euo pipefail
umask 022
DEST="${1:?Informe o diretório de preparação}"
install -Dm755 bin/mainuan-atualizador-recursos "$DEST/usr/bin/mainuan-atualizador-recursos"
install -d "$DEST/usr/lib/mainuan-atualizador-recursos/mainuan_recursos"
install -m644 src/mainuan_recursos/*.py "$DEST/usr/lib/mainuan-atualizador-recursos/mainuan_recursos/"
install -Dm644 src/mainuan_recursos/assets/mainuan-novidades.png "$DEST/usr/lib/mainuan-atualizador-recursos/mainuan_recursos/assets/mainuan-novidades.png"
# Entradas .desktop: modelos em inglês + traduções de po/ (msgfmt --desktop).
install -d "$DEST/usr/share/applications"
msgfmt --desktop --template=data/org.mainuan.Recursos.desktop.in -d po -o "$DEST/usr/share/applications/org.mainuan.Recursos.desktop"
chmod 644 "$DEST/usr/share/applications/org.mainuan.Recursos.desktop"
# Verificação da sessão (--check): temporizador de usuário, 10 a 20 min após o login,
# habilitado pelo próprio pacote em graphical-session.target.wants.
install -Dm644 -t "$DEST/usr/lib/systemd/user" data/systemd/user/mainuan-recursos-check.service data/systemd/user/mainuan-recursos-check.timer
install -d "$DEST/usr/lib/systemd/user/graphical-session.target.wants"
ln -s ../mainuan-recursos-check.timer "$DEST/usr/lib/systemd/user/graphical-session.target.wants/mainuan-recursos-check.timer"
# Catálogos gettext: /usr/share/locale/<idioma>/LC_MESSAGES/mainuan-atualizador-recursos.mo
bash po/i18n.sh compile "$DEST/usr/share/locale"
install -Dm644 data/atualizador-recursos.json "$DEST/etc/mainuan/atualizador-recursos.json"
install -Dm644 data/mainuan-recursos.svg "$DEST/usr/share/icons/hicolor/scalable/apps/mainuan-recursos.svg"
install -d "$DEST/usr/share/doc/mainuan-atualizador-recursos/examples"
install -m644 README.md LICENSE "$DEST/usr/share/doc/mainuan-atualizador-recursos/"
install -m644 docs/*.md "$DEST/usr/share/doc/mainuan-atualizador-recursos/"
install -m644 examples/*.json "$DEST/usr/share/doc/mainuan-atualizador-recursos/examples/"
install -Dm644 data/man/mainuan-atualizador-recursos.1 "$DEST/usr/share/man/man1/mainuan-atualizador-recursos.1"

gzip -n -9 -c debian/changelog > "$DEST/usr/share/doc/mainuan-atualizador-recursos/changelog.gz"
gzip -n -9 "$DEST/usr/share/man/man1/mainuan-atualizador-recursos.1"
