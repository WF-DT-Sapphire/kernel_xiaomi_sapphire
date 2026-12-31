##############################################################################
# Autor: WhoFoss
# Programa: anykernel.sh
#
# DESCRIÇÃO: Instala o kernel compilado na partição boot do sapphire
# Dependências: AnyKernel3, OrangeFox
# Recursos: verifica o aparelho e o slot ativo; preserva o ramdisk
##############################################################################

### AnyKernel3
properties() { '
kernel.string=Kernel sapphire by WhoFoss
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=sapphire
device.name2=sapphiren
'; }

#------------------------------------------------------------------------------#
# Partição
#------------------------------------------------------------------------------#
BLOCK=boot
IS_SLOT_DEVICE=1
RAMDISK_COMPRESSION=auto
PATCH_VBMETA_FLAG=auto

. tools/ak3-core.sh

#------------------------------------------------------------------------------#
# Instalação
#------------------------------------------------------------------------------#
split_boot
flash_boot

#------------------------------------------------------------------------------#
# NetHunter full: payload WiFi -> /data/local/tmp/wifi (somente zip nethunter)
# Não usa do.modules (AK3 não toca em /system); insmod é feito pelo engine.sh
#------------------------------------------------------------------------------#
nh_install_wifi_payload() {
  local src="${AKHOME:-$PWD}/nethunter/wifi"
  local dst=/data/local/tmp/wifi
  local f ok=0 total=9 blk

  [ -d "$src" ] || { ui_print "NetHunter: payload nao presente no zip, pulando."; return 0; }
  ui_print "NetHunter: instalando payload WiFi em $dst"

  # Garante /data montado rw (OrangeFox descriptografado ja monta; AK3 pode montar ro)
  if ! mount | grep -q ' /data '; then
    mount /data 2>/dev/null || true
    if ! mount | grep -q ' /data '; then
      for blk in /dev/block/mapper/userdata /dev/block/bootdevice/by-name/userdata /dev/block/by-name/userdata; do
        [ -e "$blk" ] && mount -o rw -t auto "$blk" /data 2>/dev/null && break
      done
    fi
  fi
  mount | grep -q ' /data ' && mount -o rw,remount /data 2>/dev/null || true

  if ! mkdir -p "$dst/fw/rtlwifi" 2>/dev/null || ! touch "$dst/.ak3_rw_test" 2>/dev/null; then
    ui_print "NetHunter: AVISO - /data nao gravavel (descriptografe /data no OrangeFox)."
    ui_print "NetHunter: kernel instalado; copie o payload depois via root/adb."
    return 0
  fi
  rm -f "$dst/.ak3_rw_test"

  for f in cfg80211.ko mac80211.ko rtl8xxxu.ko iw aireplay-ng airodump-ng iwpriv deauth engine.sh; do
    if [ ! -f "$src/$f" ]; then
      ui_print "NetHunter: AVISO - ausente no zip: $f"
      continue
    fi
    cp -pf "$src/$f" "$dst/$f" 2>/dev/null || { ui_print "NetHunter: AVISO - falha ao copiar $f"; continue; }
    chmod 755 "$dst/$f" 2>/dev/null || true
    cmp -s "$src/$f" "$dst/$f" && ok=$((ok + 1)) || ui_print "NetHunter: AVISO - verificacao falhou: $f"
  done

  if [ -f "$src/fw/rtlwifi/rtl8188fufw.bin" ]; then
    cp -pf "$src/fw/rtlwifi/rtl8188fufw.bin" "$dst/fw/rtlwifi/rtl8188fufw.bin" 2>/dev/null && \
      chmod 644 "$dst/fw/rtlwifi/rtl8188fufw.bin" 2>/dev/null || true
  fi

  [ -x /system/bin/chcon ] && /system/bin/chcon -R u:object_r:shell_data_file:s0 "$dst" 2>/dev/null || true
  sync

  if [ "$ok" -eq "$total" ]; then
    ui_print "NetHunter: OK ($ok/$total arquivos verificados em $dst)"
  else
    ui_print "NetHunter: AVISO ($ok/$total arquivos verificados; kernel instalado)"
  fi
}
nh_install_wifi_payload
