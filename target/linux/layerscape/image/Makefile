# SPDX-License-Identifier: GPL-2.0-only
#
# Copyright (C) 2016 Jiang Yutang <jiangyutang1978@gmail.com>

include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/image.mk

LS_SD_KERNELPART_SIZE = 40
LS_SD_KERNELPART_OFFSET = 16
LS_SD_ROOTFSPART_OFFSET = 64

ifeq ($(DUMP),)
LS_SD_IMAGE_SIZE = $(shell echo $$((($(LS_SD_ROOTFSPART_OFFSET) + \
	$(CONFIG_TARGET_ROOTFS_PARTSIZE)))))
endif

# The limitation of flash sysupgrade.bin is 1MB dtb + 16MB kernel + 32MB rootfs
LS_SYSUPGRADE_IMAGE_SIZE = 49m

# The WatchGuard Firebox device trees are maintained out-of-tree under
# dts/freescale. Keeping them out of files/ means editing them never
# changes the kernel prepare stamp (which hashes files/) and does not
# force a full kernel rebuild.
#
# $(DEVICE_DTS_DIR) (set in armv8_64b.mk) points at WATCHGUARD_DTS_DIR:
#  - include/image.mk's Device/Build/dtb compiles $(KDIR)/image-<dts>.dtb
#    from $(DEVICE_DTS_DIR) during compile-dtb (schema validation), which
#    runs BEFORE image_prepare, so the .dts files must be staged there via
#    the pattern rule below;
#  - the image builder (ls-append-dtb, fit) reads the final .dtbs from
#    there, which is what Image/Prepare produces.
WATCHGUARD_DTS_SRC := $(TOPDIR)/target/linux/$(BOARD)/dts/freescale
WATCHGUARD_DTS_DIR := $(KDIR)/tmp/dts/freescale

# The board dts/dtsi include upstream dtsi's (fsl-ls1043a.dtsi, ...).
# Stage symlinks for the whole upstream set so cpp can resolve every
# quoted include relative to the staged dir; symlinks follow kernel
# re-extraction automatically, so this is a one-shot stamp.
$(WATCHGUARD_DTS_DIR)/.upstream-staged:
	mkdir -p $(WATCHGUARD_DTS_DIR)
	ln -sf $(DTS_DIR)/freescale/*.dtsi $(WATCHGUARD_DTS_DIR)/
	touch $@

# Order-only prerequisites so the compile-dtb targets (which run before
# image_prepare) see the staged sources; order-only (not a normal prereq)
# to avoid timestamp ping-pong with the FORCE targets.
$(KDIR)/image-fsl-ls1043a-watchguard-firebox-t20.dtb: | $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20.dts $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox.dtsi $(WATCHGUARD_DTS_DIR)/.upstream-staged
$(KDIR)/image-fsl-ls1043a-watchguard-firebox-t20-w.dtb: | $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20-w.dts $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox.dtsi $(WATCHGUARD_DTS_DIR)/.upstream-staged
$(KDIR)/image-fsl-ls1043a-watchguard-firebox-t40.dtb: | $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40.dts $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox.dtsi $(WATCHGUARD_DTS_DIR)/.upstream-staged
$(KDIR)/image-fsl-ls1043a-watchguard-firebox-t40-w.dtb: | $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40-w.dts $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox.dtsi $(WATCHGUARD_DTS_DIR)/.upstream-staged
$(KDIR)/image-fsl-ls1043a-watchguard-firebox-t45.dtb: | $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t45.dts $(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox.dtsi $(WATCHGUARD_DTS_DIR)/.upstream-staged
$(WATCHGUARD_DTS_DIR)/%.dts: $(WATCHGUARD_DTS_SRC)/%.dts
	mkdir -p $(dir $@)
	cp -f $< $@
$(WATCHGUARD_DTS_DIR)/%.dtsi: $(WATCHGUARD_DTS_SRC)/%.dtsi
	mkdir -p $(dir $@)
	cp -f $< $@

define Image/Prepare
	# Stage the out-of-tree sources and build the WatchGuard Firebox
	# .dtbs into $(WATCHGUARD_DTS_DIR).
	# NOTE: expanded once at parse time (global context), so the board
	# list must not depend on per-device variables. One explicit call to
	# Image/BuildDTB per source line: make 4.3 joins foreach results with
	# spaces, which would merge the multi-line BuildDTB recipe into a
	# single broken shell line.
	mkdir -p $(WATCHGUARD_DTS_DIR)
	ln -sf $(DTS_DIR)/freescale/*.dtsi $(WATCHGUARD_DTS_DIR)/
	cp -f $(WATCHGUARD_DTS_SRC)/*.dts $(WATCHGUARD_DTS_SRC)/*.dtsi $(WATCHGUARD_DTS_DIR)/
	$(call Image/BuildDTB,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20.dts,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20.dtb)
	$(call Image/BuildDTB,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20-w.dts,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t20-w.dtb)
	$(call Image/BuildDTB,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40.dts,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40.dtb)
	$(call Image/BuildDTB,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40-w.dts,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t40-w.dtb)
	$(call Image/BuildDTB,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t45.dts,$(WATCHGUARD_DTS_DIR)/fsl-ls1043a-watchguard-firebox-t45.dtb)
endef

define Build/ls-clean
	rm -f $@
endef

define Build/ls-append
	dd if=$(STAGING_DIR_IMAGE)/$(1) >> $@
endef

define Build/ls-append-dtb
	dd if=$(DEVICE_DTS_DIR)/$(1).dtb >> $@
endef

define Build/ls-append-kernel
	mkdir -p $@.tmp && \
	cp $(IMAGE_KERNEL) $@.tmp/fitImage && \
	make_ext4fs -J -L kernel -l "$(LS_SD_KERNELPART_SIZE)M" \
		$(if $(SOURCE_DATE_EPOCH),-T $(SOURCE_DATE_EPOCH)) \
		"$@.kernel.part" "$@.tmp" && \
	dd if=$@.kernel.part >> $@ && \
	rm -rf $@.tmp && \
	rm -f $@.kernel.part
endef

define Build/ls-append-sdhead
	./gen_sdcard_head_img.sh $(STAGING_DIR_IMAGE)/$(1)-sdcard-head.img \
		$(LS_SD_KERNELPART_OFFSET) $(LS_SD_KERNELPART_SIZE) \
		$(LS_SD_ROOTFSPART_OFFSET) $(CONFIG_TARGET_ROOTFS_PARTSIZE)
	dd if=$(STAGING_DIR_IMAGE)/$(1)-sdcard-head.img >> $@
endef

define Build/traverse-fit-ls1088
    ./mkits-multiple-config.sh -o $@.its -A $(LINUX_KARCH) \
	-v $(LINUX_VERSION) -k $@ -a $(KERNEL_LOADADDR) \
	-e $(if $(KERNEL_ENTRY),$(KERNEL_ENTRY),$(KERNEL_LOADADDR)) \
	-C gzip -c 1 -c 2 \
	-d $(DTS_DIR)/freescale/fsl-ls1088a-ten64.dtb \
	-D "TEN64" -n "ten64" -a $(FDT_LOADADDR) -c 1 \
	-d $(DTS_DIR)/freescale/fsl-ls1088a-rdb.dtb \
	-D "LS1088ARDB" -n "ls1088ardb" -a $(FDT_LOADADDR) -c 2
	PATH=$(LINUX_DIR)/scripts/dtc:$(PATH) mkimage -f $@.its $@.new
	@mv -f $@.new $@
endef

define Device/fix-sysupgrade
  DEVICE_COMPAT_VERSION := 2.0
  DEVICE_COMPAT_MESSAGE := DTB was added to sysupgrade. Image format is different. \
	To use sysupgrade You need to change firmware partition in bootargs to "49m@0xf00000(firmware)" and saveenv. \
	After that, You can use "sysupgrade -F".
endef

define Device/rework-sdcard-images
  DEVICE_COMPAT_VERSION := 2.0
  DEVICE_COMPAT_MESSAGE := SD-card images were changed to squashfs + ext4 overlay combined images. \
	It is required to flash the entire sd-card again and manually copy config.
endef

include $(SUBTARGET).mk

$(eval $(call BuildImage))
