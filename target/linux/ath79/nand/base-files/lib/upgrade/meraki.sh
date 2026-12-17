# SPDX-License-Identifier: GPL-2.0-only
#
# Copyright (C) 2019 Jeff Kletsky
# Copyright (C) 2026 Hal Martin
#

meraki_nand_nor_do_upgrade() {
	# migrate storage
	migrate_meraki_z1_nor || {
		logger -t "upgrade" "ERROR: storage migration failed, aborting upgrade"
		>&2 echo "Storage migration failed, aborting upgrade"
		return 1
	}

	local upgrade_file="$1"

	local pn
	local found=""
	local err

	for pn in "nand_${CI_KERNPART}" "$CI_KERNPART" ; do	# kernel
		if [ "$(find_mtd_index "$pn")" ] ; then
			CI_KERNPART="$pn"
			break
		fi
	done
	for pn in "nand_${CI_UBIPART}" "$CI_UBIPART" ; do	# ubi
		if [ "$(find_mtd_index "$pn")" ] ; then
			CI_UBIPART="$pn"
			break
		fi
	done
	for pn in "nand_${CI_ROOTPART}" "$CI_ROOTPART" ; do	#rootfs
		if [ "$(find_mtd_index "$pn")" ] ; then
			CI_ROOTPART="$pn"
			break
		fi
	done
	>&2 echo "Running NAND upgrade"
	nand_do_upgrade "$upgrade_file"
}

verify_copy() {
	local src="$1" dst="$2" size="$3"
	local src_hash dst_hash

	[ -r "$src" ] || return 1

	src_hash=$(dd if="$src" bs="$size" count=1 2>/dev/null | md5sum | awk '{print $1}')
	dd if="$src" of="$dst" bs="$size" count=1 conv=fsync 2>/dev/null || return 1
	dst_hash=$(dd if="$dst" bs="$size" count=1 2>/dev/null | md5sum | awk '{print $1}')

	if [ "$src_hash" != "$dst_hash" ]; then
		logger -t "upgrade" "ERROR: hash mismatch (source=$src_hash, dest=$dst_hash)"
		return 1
	fi
}

migrate_meraki_z1_nor() {
	# rootfs_data already exists in ubi, running OpenWrt; skip migration
	ubi_vol=$(nand_find_volume ubi0 rootfs_data)
	[ -n "$ubi_vol" ] && return

	# 2nd sanity check, does board-config exist with valid magic?
	magic=$(dd if=/dev/mtdblock"$(find_mtd_index board-config)" bs=4 count=1 2>/dev/null | grep -c 5311)
	[ $magic -eq 1 ] && return

	# detach any attached ubi
	ubi_part=$(find_mtd_index ubi)
	[ -n "$ubi_part" ] && ubidetach -m "$ubi_part"

	# attach the original ubi NAND
	ubi_part=$(find_mtd_index origubi)
	[ -n "$ubi_part" ] && ubiattach -m "$ubi_part" || return 1

	local copy_fail=0

	# Copy board-config from ubivol to mtd1
	ubi_vol=$(nand_find_volume ubi0 board-config)
	if [ -z "$ubi_vol" ]; then
		logger -t "upgrade" "ERROR: source volume board-config not found in origubi"
		copy_fail=1
	else
		verify_copy "/dev/$ubi_vol" "/dev/mtdblock$(find_mtd_index board-config)" 248 || copy_fail=1
	fi

	# Copy caldata from ubivol to mtd
	ubi_vol=$(nand_find_volume ubi0 caldata)
	if [ -z "$ubi_vol" ]; then
		logger -t "upgrade" "ERROR: source volume caldata not found in origubi"
		copy_fail=1
	else
		verify_copy "/dev/$ubi_vol" "/dev/mtdblock$(find_mtd_index art)" 131072 || copy_fail=1
	fi

	# Both copies must succeed before erasing the original data
	if [ $copy_fail -ne 0 ]; then
		logger -t "upgrade" "ERROR: migration backup incomplete, aborting before ubiformat"
		ubidetach -m "$ubi_part"
		ubiattach -m "$(find_mtd_index origubi)" || true
		return 1
	fi

	# Update MAC address
	mac_addr=$(dd if=/dev/mtdblock"$(find_mtd_index board-config)" bs=2 skip=51 count=3 2>/dev/null | hexdump -C | awk 'NR==1{print;exit}' | awk '{print $2":"$3":"$4":"$5":"$6":"$7}')
	[ -n "$mac_addr" ] && fw_setenv ethaddr "$mac_addr"

	# Detach ubi
	ubidetach -m "$ubi_part"

	# Create new ubi filesystem on virtual mtd "ubi"
	ubiformat "/dev/mtd$(find_mtd_index ubi)" -y
}
