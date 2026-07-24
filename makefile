lfar:
	lfrt lua Data/bin/tbfs.lua -c src out.lfar

clean:
	rm out.lfar

install:
	cp out.lfar $(HOME)/.config/lfrt/prg/lfdev.lfar
	$(MAKE) clean

release:
	cp out.lfar ref.lfar
	cp -r Data/* PKG/User/.lfdev

lfpk:
	cp ref.lfar PKG/lfrtBin/lfdev.lfar
	lfrt lua Data/bin/tbfs.lua -c PKG PKG/_FILES_.tbfs
	lfrt lua Data/bin/tbfs.lua -c PKG lfpk/lfrt/latest.lfpk

ALL:
	$(MAKE) lfar
	$(MAKE) release
	$(MAKE) lfpk -B
	$(MAKE) install


