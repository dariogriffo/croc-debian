<div align="center">

# croc

**Easily and securely send things from one computer to another.**

![GitHub Release](https://img.shields.io/github/v/release/schollz/croc?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/schollz/croc)

</div>

## About

croc sends files, folders and text between two computers using a short code
phrase. Both sides derive a shared key from the code (PAKE), so the transfer
is end-to-end encrypted. Interrupted transfers resume, and it works through
NAT and firewalls.

On the sending machine:

```sh
croc send file.txt
```

It prints a code phrase. On the receiving machine:

```sh
croc <code-phrase>
```

(On Linux and macOS the receiver passes the code through the `CROC_SECRET`
environment variable: `CROC_SECRET=<code-phrase> croc`.)

## The relay

Both computers meet on a relay. **By default that is one of the public relays
run by upstream** (listed in the `relays.getcroc.com` DNS record, falling back
to `1.getcroc.com` through `4.getcroc.com`; the built-in default name is
`croc.schollz.com:9009`). The relay only passes encrypted data along; it
cannot read it. With the public relays croc also looks up a short startup
banner from upstream.

To use your own relay instead, start one on a machine both sides can reach
(TCP ports 9009-9013):

```sh
croc relay
```

and point both sides at it (a custom relay also skips the banner lookup):

```sh
croc --relay myrelay.example.com:9009 send file.txt
croc --relay myrelay.example.com:9009 <code-phrase>
```

`CROC_RELAY` sets the same thing from the environment, and `--pass` /
`CROC_PASS` sets the relay's password (the default is `pass123`).
`--local` keeps a transfer on the local network.

## Updates

**Updates come through apt.** `croc update` refuses to touch the packaged
`/usr/bin/croc` and tells you to use the package manager. On send and
receive croc checks GitHub for a newer release; `--no-update-check` or
`CROC_NO_UPDATE_CHECK=1` turns that off.

Shell completions for bash, zsh and fish and a man page (`man croc`) are
installed. Licences of the code compiled into the binary are in
`/usr/share/doc/croc/`.

**[Read the documentation](https://github.com/schollz/croc#readme)**
