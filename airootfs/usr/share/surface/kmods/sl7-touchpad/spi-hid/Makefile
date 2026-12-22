# surface-kmods passes SPI_HID_NAME=spi-hid-qspi for kernels whose own spi-hid
# is a different driver (linux-surface 7.3.10 and later).
SPI_HID_NAME ?= spi-hid
obj-m += $(SPI_HID_NAME).o
$(SPI_HID_NAME)-objs := spi-hid-core.o
