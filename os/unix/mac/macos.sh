#!/bin/bash
set -euo pipefail 

###############################################################################
# Initial Setup                                                               #
###############################################################################


# ===========

# Crear enlaces simbólicos para la configuración de VS Code

# Rutas destino
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
KEYBINDINGS_FILE="$VSCODE_USER_DIR/keybindings.json"
SETTINGS_FILE="$VSCODE_USER_DIR/settings.json"

# Rutas fuente
SOURCE_KEYBINDINGS="$HOME/.dotfiles/os/unix/packages/vscode/.config/Code/User/keybindings.json"
SOURCE_SETTINGS="$HOME/.dotfiles/os/unix/packages/vscode/.config/Code/User/settings.json"

# Crear directorio de destino si no existe
mkdir -p "$VSCODE_USER_DIR"

# Eliminar archivos existentes si existen
[[ -e "$KEYBINDINGS_FILE" || -L "$KEYBINDINGS_FILE" ]] && rm -rf "$KEYBINDINGS_FILE"
[[ -e "$SETTINGS_FILE" || -L "$SETTINGS_FILE" ]] && rm -rf "$SETTINGS_FILE"

# Crear enlaces simbólicos
ln -s "$SOURCE_KEYBINDINGS" "$KEYBINDINGS_FILE"
ln -s "$SOURCE_SETTINGS" "$SETTINGS_FILE"


# =============
# Close any open System Preferences panes to prevent settings overrides
osascript -e 'tell application "System Preferences" to quit'

# Ask for the administrator password upfront
sudo -v

# Keep-alive: update existing `sudo` timestamp until the script finishes
while true; do
  sudo -n true
  sleep 60
  kill -0 "$$" || exit
done 2>/dev/null &

###############################################################################
# Folders                                                                     #
###############################################################################

# Crear carpeta Developer en el home
mkdir -p "$HOME/Developer"

###############################################################################
# General System Settings                                                     #
###############################################################################

# Show scrollbars only when scrolling
defaults write NSGlobalDomain AppleShowScrollBars -string "WhenScrolling"

# Disable "Are you sure you want to open this application?" dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Disable automatic capitalization and autocorrect
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g WebAutomaticTextReplacementEnabled -bool false

# Disable press-and-hold accent popup; long-press repeats the key instead
# (accents still work via dead keys: Option+e/n/u then the letter)
defaults write -g ApplePressAndHoldEnabled -bool false

###############################################################################
# Input Devices: Trackpad, Keyboard, and Mouse                                #
###############################################################################

# Enable tap-to-click for this user and login screen
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

###############################################################################
# Localization                                                                #
###############################################################################

# Set language and measurement units
defaults write NSGlobalDomain AppleLanguages -array "en-US" "es-US" "en"

# Keyboard input sources: English (US) default, Spanish (Latin American) second
defaults write com.apple.HIToolbox AppleEnabledInputSources -array \
  '{ "InputSourceKind" = "Keyboard Layout"; "KeyboardLayout ID" = 252; "KeyboardLayout Name" = ABC; }' \
  '{ "InputSourceKind" = "Keyboard Layout"; "KeyboardLayout ID" = 89; "KeyboardLayout Name" = "Latin American"; }'
defaults write NSGlobalDomain AppleMeasurementUnits -string "Centimeters"
defaults write NSGlobalDomain AppleMetricUnits -bool true

###############################################################################
# Security                                                                    #
###############################################################################

# Require password immediately after sleep or screen saver
defaults write com.apple.screensaver askForPassword -int 1
defaults write com.apple.screensaver askForPasswordDelay -int 0

###############################################################################
# Finder                                                                      #
###############################################################################

# Show all filename extensions
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true

# Show status bar and path bar in Finder
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool true

# Keep folders on top when sorting by name
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Enable "Use Stacks" on the desktop
defaults write com.apple.finder FXUseStacks -bool true

# Search the current folder by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

# Disable warnings for changing file extensions and emptying the Trash
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder WarnOnEmptyTrash -bool false

# Avoid creating .DS_Store files on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Disable the warning before emptying the Trash
defaults write com.apple.finder WarnOnEmptyTrash -bool false


###############################################################################
# Dock                                                                        #
###############################################################################

# Use the "genie" effect for minimizing windows
defaults write com.apple.dock mineffect -string "genie"

# Minimize windows into their application’s icon
defaults write com.apple.dock minimize-to-application -bool false

# Show indicator lights for open applications
defaults write com.apple.dock show-process-indicators -bool true

# Automatically hide and show the Dock
defaults write com.apple.dock autohide -bool true

# TODOs and Customizations
defaults write -g NSUserKeyEquivalents '{
  Bottom = "@^↓";
  "Bottom & Top" = "@^$↓";
  "Bottom Left" = "@^j";
  "Bottom Right" = "@^k";
  Center = "@^c";
  Fill = "@^f";
  Left = "@^←";
  "Left & Right" = "@^$←";
  "Paste and Match Style" = "@$v";
  Quarters = "@^$q";
  Right = "@^→";
  "Right & Left" = "@^$→";
  Top = "@^↑";
  "Top & Bottom" = "@^$↑";
  "Top Left" = "@^u";
  "Top Right" = "@^i";
}'

###############################################################################
# Login Items                                                                 #
###############################################################################

# Remove apps from "Open at Login"
osascript -e 'tell application "System Events" to delete login item "Warp"' 2>/dev/null


# Apply Changes                                                               #
###############################################################################

# Restart Finder and Dock to apply changes
killall Finder
killall Dock
