BOARDNAME := Generic devices with NAND flash

FEATURES += nand

DEFAULT_PACKAGES += kmod-switch-ar8xxx wpad-basic-mbedtls

define Target/Description
	Firmware for boards using Qualcomm Atheros, MIPS-based SoCs
	in the ar72xx and subsequent series, with support for NAND flash
endef
