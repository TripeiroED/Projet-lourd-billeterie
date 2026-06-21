#!/usr/bin/env bash
#
# Build de production (Linux / macOS) de l'application Billeterie.
# Produit une "app-image" jpackage autonome qui pointe vers la base de PROD.
#
# Les identifiants de la base sont fournis par variables d'environnement
# (jamais codés en dur dans le repo) :
#
#   export DB_URL="jdbc:mysql://<host>:3306/billeterie?useSSL=true&serverTimezone=UTC"
#   export DB_USER="admin"
#   export DB_PASSWORD="********"
#
# JavaFX est requis. Indiquer le dossier lib du SDK JavaFX via :
#   export JAVAFX_LIB="/chemin/vers/javafx-sdk/lib"
#
# Pour produire un paquet .deb au lieu d'une app-image :
#   PKG_TYPE=deb ./build.sh
#
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$PROJECT_DIR/src"
BIN="$PROJECT_DIR/bin"
DIST="$PROJECT_DIR/dist"
BUILD="$PROJECT_DIR/build"
LIB="$PROJECT_DIR/lib"
MAIN="billeterie.view.App"
APPNAME="Billeterie"
PKG_TYPE="${PKG_TYPE:-app-image}"
JAVAFX_LIB="${JAVAFX_LIB:-}"

require() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "ERREUR : variable d'environnement $name non définie." >&2
    echo "Définir DB_URL, DB_USER, DB_PASSWORD et JAVAFX_LIB avant de lancer ce script." >&2
    exit 1
  fi
}

require DB_URL
require DB_USER
require DB_PASSWORD

if [[ -z "$JAVAFX_LIB" || ! -d "$JAVAFX_LIB" ]]; then
  echo "ERREUR : JAVAFX_LIB doit pointer vers le dossier lib du SDK JavaFX." >&2
  exit 1
fi

echo "[1/5] Nettoyage des dossiers de build..."
rm -rf "$BIN" "$DIST" "$BUILD"
mkdir -p "$BIN" "$DIST"

echo "[2/5] Compilation..."
javac --release 21 \
  --module-path "$JAVAFX_LIB" \
  --add-modules javafx.controls,javafx.fxml \
  -cp "$LIB/*" \
  -d "$BIN" \
  "$SRC"/billeterie/model/*.java \
  "$SRC"/billeterie/controller/*.java \
  "$SRC"/billeterie/utils/*.java \
  "$SRC"/billeterie/view/*.java

echo "[3/5] Copie des dépendances runtime (JDBC, ZXing, JavaFX) dans dist..."
cp "$LIB"/*.jar "$DIST"/
cp "$JAVAFX_LIB"/*.jar "$DIST"/

echo "[4/5] Création du JAR applicatif..."
jar --create \
  --file "$DIST/$APPNAME.jar" \
  --main-class "$MAIN" \
  -C "$BIN" .

echo "[5/5] Construction du paquet distribuable (jpackage, type=$PKG_TYPE)..."
JMODS=""
if [[ -d "$JAVA_HOME/jmods" ]]; then
  JMODS=":$JAVA_HOME/jmods"
fi

jpackage \
  --type "$PKG_TYPE" \
  --name "$APPNAME" \
  --input "$DIST" \
  --main-jar "$APPNAME.jar" \
  --main-class "$MAIN" \
  --dest "$BUILD" \
  --module-path "${JAVAFX_LIB}${JMODS}" \
  --add-modules javafx.controls,javafx.fxml,java.base,java.sql,java.naming,java.desktop \
  --java-options "-Ddb.url=$DB_URL" \
  --java-options "-Ddb.user=$DB_USER" \
  --java-options "-Ddb.password=$DB_PASSWORD"

echo
echo "=================================="
echo "  SUCCESS"
echo "  Paquet généré dans : $BUILD"
echo "=================================="
