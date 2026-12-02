### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=Melt Kernel for marble (built from source)
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=marble
device.name2=marblein
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties


### AnyKernel install

## boot shell variables
block=boot
is_slot_device=1
ramdisk_compression=auto
patch_vbmeta_flag=auto
no_magisk_check=true

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh

# Dump and split the installed boot image; the stock ramdisk is kept untouched.
split_boot # skip ramdisk unpack

# Temp fix: do not let magiskboot modify os_version/os_patch_level of the boot
# image (Magisk issue #8424).  Removing the values from the working header makes
# magiskboot leave the original ones alone during repacking.
sed -i '/^os_version=/d; /^os_patch_level=/d' "${split_img}/header"

# Only the kernel Image is replaced; dtb/dtbo and modules stay stock.
flash_boot
