#!/bin/bash
# Description: OpenWrt DIY script part 2 (After Update feeds)

# 1. Tạo file DTS chuẩn xác cho OrayBox X6
cat << 'EOF' > target/linux/ramips/dts/mt7621_oray_box-x6.dts
// SPDX-License-Identifier: GPL-2.0-or-later OR MIT

#include "mt7621_xiaomi_nand_128m.dtsi"
#include <dt-bindings/leds/common.h>
#include <dt-bindings/gpio/gpio.h>
#include <dt-bindings/input/input.h>

/ {
	compatible = "oray,box-x6", "mediatek,mt7621-soc";
	model = "OrayBox X6";

	aliases {
		led-boot = &led_status_yellow;
		led-failsafe = &led_status_red;
		led-running = &led_status_blue;
		led-upgrade = &led_status_yellow;
		label-mac-device = &gmac0;
	};

	keys {
		compatible = "gpio-keys";
		reset {
			label = "reset";
			gpios = <&gpio 18 GPIO_ACTIVE_LOW>;
			linux,code = <KEY_RESTART>;
		};
	};

	leds {
		compatible = "gpio-leds";

		led_status_red: led-0 {
			color = <LED_COLOR_ID_RED>;
			function = LED_FUNCTION_STATUS;
			gpios = <&gpio 6 GPIO_ACTIVE_LOW>;
		};

		led_status_blue: led-1 {
			color = <LED_COLOR_ID_BLUE>;
			function = LED_FUNCTION_STATUS;
			gpios = <&gpio 8 GPIO_ACTIVE_LOW>;
		};

		led_status_yellow: led-2 {
			color = <LED_COLOR_ID_YELLOW>;
			function = LED_FUNCTION_STATUS;
			gpios = <&gpio 10 GPIO_ACTIVE_LOW>;
		};
	};

	reg_usb_vbus: regulator {
		compatible = "regulator-fixed";
		regulator-name = "usb_vbus";
		regulator-min-microvolt = <5000000>;
		regulator-max-microvolt = <5000000>;
		gpios = <&gpio 12 GPIO_ACTIVE_HIGH>;
		enable-active-high;
	};
};

&xhci {
	vbus-supply = <&reg_usb_vbus>;
	status = "okay";
};

&pcie {
	status = "okay";
};

&pcie0 {
	wifi@0,0 {
		compatible = "pci14c3,7603";
		reg = <0x0000 0 0 0 0>;
		nvmem-cells = <&eeprom_factory_0>;
		nvmem-cell-names = "eeprom";
		ieee80211-freq-limit = <2400000 2500000>;
	};
};

&pcie1 {
	wifi@0,0 {
		compatible = "pci14c3,7662";
		reg = <0x0000 0 0 0 0>;
		nvmem-cells = <&eeprom_factory_8000>;
		nvmem-cell-names = "eeprom";
		ieee80211-freq-limit = <5000000 6000000>;
	};
};

&gmac0 {
	nvmem-cells = <&macaddr_factory_e006>;
	nvmem-cell-names = "mac-address";
	phy-mode = "rgmii";
	fixed-link {
		speed = <1000>;
		full-duplex;
	};
};

&gmac1 {
	status = "okay";
	phy-mode = "rgmii";
	fixed-link {
		speed = <1000>;
		full-duplex;
	};
};

&switch0 {
	ports {
		port@0 {
			status = "okay";
			label = "wan1";
			nvmem-cells = <&macaddr_factory_e000>;
			nvmem-cell-names = "mac-address";
		};

		port@1 {
			status = "okay";
			label = "lan1";
		};

		port@2 {
			status = "okay";
			label = "lan2";
		};

		port@3 {
			status = "okay";
			label = "lan3";
		};

		port@4 {
			status = "okay";
			label = "lan4";
		};
	};
};

&mdio0 {
	switch1: switch@1e {
		compatible = "mediatek,mt7530";
		reg = <0x1e>;
		reset-gpios = <&gpio 19 GPIO_ACTIVE_LOW>;

		ports {
			#address-cells = <1>;
			#size-cells = <0>;

			port@0 {
				reg = <0>;
				label = "wan2";
			};

			port@1 {
				reg = <1>;
				label = "lan5";
			};

			port@2 {
				reg = <2>;
				label = "lan6";
			};

			port@3 {
				reg = <3>;
				label = "lan7";
			};

			port@4 {
				reg = <4>;
				label = "lan8";
			};

			port@6 {
				reg = <6>;
				label = "cpu";
				ethernet = <&gmac1>;
				phy-mode = "rgmii";
				fixed-link {
					speed = <1000>;
					full-duplex;
				};
			};
		};
	};
};

&state_default {
	gpio {
		groups = "jtag", "uart2", "uart3", "wdt", "pcie";
		function = "gpio";
	};
};
EOF

# 2. Khai báo thiết bị vào Makefile
cat << 'EOF' >> target/linux/ramips/image/mt7621.mk

define Device/oray_box-x6
  $(Device/dsa-migration)
  $(Device/nand)
  DEVICE_VENDOR := Oray
  DEVICE_MODEL := Box X6
  DEVICE_PACKAGES := kmod-mt7603 kmod-mt76x2 kmod-usb3
endef
TARGET_DEVICES += oray_box-x6
EOF