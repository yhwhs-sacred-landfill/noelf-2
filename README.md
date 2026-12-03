# noelf

A minimal ld.so for raw binaries.

Build with `make` and run the example with `make check`. `make install`
installs the loader as `bin/noelf` and the examples under `lib/noelf`.
`make develop` links those files from the checkout. Both use `PREFIX`
(default `~/.global`) and accept `DESTDIR` for staging. `make uninstall`
removes the installed files and `make clean` removes the local build.
