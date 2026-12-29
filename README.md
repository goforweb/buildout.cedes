# buildout.cedes

Buildout of the Plone site of CeDES (`cedes.core`).

## Variables

Everything that depends on the computer or on the server is in `port.cfg`: ports, id of the site,
Zope user, threads, caches and belga.press settings. This file contains passwords, it is ignored by
git because this repository is public.

```bash
make port.cfg       # creates it from port.cfg.example, "make" also does it when it is missing
make buildout       # development (buildout.cfg)
make buildout prod.cfg
```

Run buildout then restart the instances after a change in `port.cfg`.
