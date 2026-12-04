# OpenID Recovery Events 1.0

An individual draft for the [OpenID Shared Signals Working Group](https://openid.net/wg/sharedsignals/).
It defines Security Event Token event types that tell a receiver how an account
recovery ended (cancelled, completed, reversed or contested), and a
per-receiver `recovery_id` on the RISC Recovery Activated event.

- **Read the draft:** the rendered page published from this repository's GitHub
  Pages site, or `openid-recovery-events-1_0.md` here.
- **Comment:** open an issue in this repository, or write to the working group's
  mailing list, [openid-specs-risc](https://lists.openid.net/mailman/listinfo/openid-specs-risc).
- **Status:** draft 00, not adopted by the working group. This is not a
  publication of the OpenID Foundation.

## Contributing

Contributions are made under the
[OpenID Foundation Contribution Agreement](https://openid.net/intellectual-property/),
as for any Shared Signals specification. Sign it before opening a pull request.

## Building

The source is kramdown-rfc markdown, built with the working group's tools:

```
gem install kramdown-rfc
pip install xml2rfc
make
```

`make` writes `openid-recovery-events-1_0.html` and `.txt`. Generated files are
not committed; the workflow in `.github/workflows/publish.yml` builds the HTML
and publishes it to GitHub Pages on every push to `main`.

## Licence

Copyright (c) 2026 Trustaige Limited. The draft's Notices section gives the
terms on which it may be reproduced and implemented.
