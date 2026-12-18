DTS_DIR := $(DTS_DIR)/fsl

define Device/adtran_ad3040
  DEVICE_VENDOR := Adtran
  DEVICE_MODEL := AD3040
  DEVICE_DTS := adtran-ad3040
  # WiFi: the 2x QCA9984 (pci0/pci1) and 1x QCA9887 (pci2) ath10k radios are
  # declared in the DTS.  Enable the ath10k-ct driver + the Candela (CT) firmware
  # for each chip family, plus wpad (hostapd + wpa_supplicant) so the radios can
  # actually be used.  kmod-ath10k-ct auto-selects kmod-mac80211/kmod-ath; the
  # firmware packages auto-select their ath10k-board-* data + the driver.  See
  # the "PCIe WiFi (ath10k)" section in adtran-ad3040.dts for the DTS nodes and
  # the on-board verification notes (BDF / MAC-cal offsets).
  DEVICE_PACKAGES := \
	kmod-eeprom-at24 kmod-hwmon-ina2xx kmod-phy-aquantia \
	kmod-ath10k-ct \
	ath10k-firmware-qca9984-ct-full-htt ath10k-firmware-qca9887-ct-full-htt \
	wpad
  KERNEL := kernel-bin | libdeflate-gzip | fit gzip $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb
  KERNEL_SUFFIX := -fit-uImage.itb
  IMAGES := sysupgrade.bin
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += adtran_ad3040
