obj-m += hello.o

KDIR := /home/chablis.linux/kernel/linux-7.0.3

all:
	$(MAKE) -C $(KDIR) M=$(PWD) modules

clean:
	$(MAKE) -C $(KDIR) M=$(PWD) clean
