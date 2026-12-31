##############################################################################
# Autor: WhoFoss
# Programa: anykernel.sh
#
# DESCRICAO: Instala o kernel compilado na particao boot do sapphire
# Dependencias: AnyKernel3, OrangeFox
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
# Particao
#------------------------------------------------------------------------------#
BLOCK=boot
IS_SLOT_DEVICE=1
RAMDISK_COMPRESSION=auto
PATCH_VBMETA_FLAG=auto

. tools/ak3-core.sh

#------------------------------------------------------------------------------#
# Instalacao
#------------------------------------------------------------------------------#
split_boot
flash_boot
