lfar:
	lfrt lfar lfdev.lfar tbfs -c src out.lfar

clean:
	rm out.lfar

install:
	cp out.lfar $(HOME)/.config/lfrt/prg/lfdev.lfar
	$(MAKE) clean

ALL:
	$(MAKE) lfar
	$(MAKE) install