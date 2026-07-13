lfar:
	lfrt lfar lfdev.lfar tbfs -c src out.lfar

clean:
	rm out.lfar

install:
	cp out.lfar $(HOME)/.config/lfrt/prg/lfdev.lfar
	$(MAKE) clean

release:
	cp out.lfar ref.lfar

ALL:
	$(MAKE) lfar
	$(MAKE) release
	$(MAKE) install


