BLOOD ?= $(shell command -v blood || echo $(HOME)/.blood/bin/blood)
APP := build/Bloody Display.app
PROGRAM := $(APP)/Contents/MacOS/BloodyDisplay

.PHONY: check test test-hardware style app package run clean format format-check

check:
	$(BLOOD) check
	$(BLOOD) lint
	cd tools && $(BLOOD) check && $(BLOOD) lint

test:
	$(BLOOD) test --skip-tag hardware
	cd tools && $(BLOOD) test

SOURCES := find package.blood src tests tools -type f -name '*.blood'

# Our own formatter, until Blood has one. tools/format/README.md tells how to delete it.
FORMAT = cd tools && $(BLOOD) build format.main -o ../build/format && cd .. && $(SOURCES) -exec build/format $(1) {} +
format:
	mkdir -p build
	$(call FORMAT)

format-check:
	mkdir -p build
	$(call FORMAT,--check)

# Problems that only a person can fix. It reads the indent, so run `make format` first.
style:
	mkdir -p build
	cd tools && $(BLOOD) build style.main -o ../build/style
	$(SOURCES) -exec build/style {} +

# Needs an external display. The screen gets darker, then goes black for a moment.
# One test at a time, because they share the screen. No cache, because a screen is not a pure function.
# The volume tests run before the tests that restart the connection, because the monitor can lose commands after that.
HARDWARE_TESTS := "reads the external" "screen data belongs" "dimming writes" "volume command" "sliders change" "trial mode" "current screen data"
test-hardware:
	for name in $(HARDWARE_TESTS); do BLOOD_NO_VERDICT_CACHE=1 $(BLOOD) test --tag hardware -k "$$name" || exit 1; done

# The signature is ad-hoc, because the project has no Apple developer account.
app:
	mkdir -p "$(APP)/Contents/MacOS" "$(APP)/Contents/Resources"
	cp support/Info.plist "$(APP)/Contents/Info.plist"
	cp support/AppIcon.icns support/MenuBarTemplate.pdf "$(APP)/Contents/Resources/"
	$(BLOOD) build -o "$(PROGRAM)"
	codesign --force --sign - "$(APP)"

package: app
	ditto -c -k --keepParent "$(APP)" build/BloodyDisplay.zip

run: app
	open "$(APP)"

clean:
	rm -rf build
