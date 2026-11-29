include $(TOPDIR)/rules.mk

PKG_NAME:=magpie
PKG_VERSION:=$(if $(MAGPIE_VERSION),$(MAGPIE_VERSION),0.0.0)
PKG_RELEASE:=1
PKG_LICENSE:=MIT

include $(INCLUDE_DIR)/package.mk

define Package/magpie
  SECTION:=net
  CATEGORY:=Network
  TITLE:=Magpie AI gateway (headless)
  URL:=https://github.com/yetone/magpie
  DEPENDS:=@(aarch64) +ca-bundle
endef

define Package/magpie/description
 Headless Magpie gateway and optional local web interface.
endef

define Package/magpie/conffiles
/etc/config/magpie
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
endef

# Build the binary from this checkout before invoking the SDK. See README.
define Build/Compile
	test -n "$(MAGPIE_BINARY)" && test -f "$(MAGPIE_BINARY)"
endef

define Package/magpie/install
	$(INSTALL_DIR) $(1)/usr/bin $(1)/usr/libexec $(1)/etc/init.d $(1)/etc/config
	$(INSTALL_BIN) $(MAGPIE_BINARY) $(1)/usr/bin/magpie
	$(INSTALL_BIN) ./files/magpie-start $(1)/usr/libexec/magpie-start
	$(INSTALL_BIN) ./files/magpie.init $(1)/etc/init.d/magpie
	$(INSTALL_CONF) ./files/magpie.config $(1)/etc/config/magpie
endef

$(eval $(call BuildPackage,magpie))
