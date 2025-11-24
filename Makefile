OSU_REPO := ppy/osu
OSU_APPIMAGE_NAME := osu.AppImage
# OSU_VERSION := $( shell curl -s https://api.github.com/repos/$(OSU_REPO)/releases/latest | jq -r '.tag_name' )
OSU_VERSION := 2025.1029.1-lazer
OSU_APPIMAGE_URL := https://github.com/$(OSU_REPO)/releases/download/$(OSU_VERSION)/$(OSU_APPIMAGE_NAME)

PACKAGE_NAME := osu-$(OSU_VERSION)-linux.deb

EXTRACTED_DIR := osu-extracted
ROOT_DIR := osu-root

$(OSU_APPIMAGE_NAME):
	@echo "Downloading osu! AppImage version $(OSU_VERSION)..."
	wget -O $@ $(OSU_APPIMAGE_URL)
	chmod +x $@

$(EXTRACTED_DIR): $(OSU_APPIMAGE_NAME)
	./$(OSU_APPIMAGE_NAME) --appimage-extract
	mv squashfs-root $(EXTRACTED_DIR)

$(ROOT_DIR): $(EXTRACTED_DIR)
	mkdir -p $(ROOT_DIR)/usr/local
	mv $(EXTRACTED_DIR)/usr/bin $(ROOT_DIR)/usr/local/bin
	mv $(EXTRACTED_DIR)/usr/share $(ROOT_DIR)/usr/local/share
	mkdir -p $(ROOT_DIR)/usr/local/share/applications
	mv $(EXTRACTED_DIR)/osu!.desktop $(ROOT_DIR)/usr/local/share/applications/

	mkdir -p $(ROOT_DIR)/usr/share/mime/packages
	cp osu-mime.xml $(ROOT_DIR)/usr/share/mime/packages/

	mkdir -p $(ROOT_DIR)/DEBIAN
	cp debian-scripts/* $(ROOT_DIR)/DEBIAN/
	sed -i "s/%OSU_VERSION%/$(OSU_VERSION)/g" $(ROOT_DIR)/DEBIAN/control

	chmod -R g-w $(ROOT_DIR)

$(PACKAGE_NAME): $(ROOT_DIR)
	dpkg-deb --root-owner-group --build $(ROOT_DIR) $@

.PHONY: all
all: $(PACKAGE_NAME)

.PHONY: install
install: $(PACKAGE_NAME)
	sudo dpkg -i $(PACKAGE_NAME) || sudo apt-get install -f

.PHONY: clean
clean:
	rm -rf $(OSU_APPIMAGE_NAME) $(EXTRACTED_DIR) $(ROOT_DIR)