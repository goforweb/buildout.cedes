#!/usr/bin/make
#

# same version as in base.cfg
plone = 6.2.3

args = $(filter-out $@,$(MAKECMDGOALS))

all: run

.PHONY: bootstrap
bootstrap:  ## Creates virtualenv and installs requirements.txt
	/srv/python31214/bin/virtualenv .
	make install-requirements

install-requirements:
	bin/python bin/pip install -r "https://dist.plone.org/release/$(plone)/requirements.txt"

port.cfg:  ## Creates the file of the variables, to adapt
	install -m 600 port.cfg.example port.cfg

.PHONY: buildout
buildout: port.cfg  ## Runs bootstrap if needed and builds the buildout
	echo "Starting Buildout on $(shell date)"
	rm -f .installed.cfg
	if ! test -f bin/buildout;then make bootstrap; else make install-requirements;fi
	if test -z "$(args)" ;then bin/python bin/buildout;else bin/python bin/buildout -c $(args);fi
	echo "Finished on $(shell date)"

.PHONY: run
run:  ## Runs buildout if needed and starts instance1 in foregroud
	if test -z "$(args)" ;then make buildout;else make buildout "$(args)";fi
	bin/zeoserver stop
	bin/zeoserver start
	bin/python bin/instance1 fg

.PHONY: cleanall
cleanall:  ## Clears build artefacts and virtualenv
	if test -f bin/instance1; then bin/instance1 stop;fi
	if test -f bin/zeoserver; then bin/zeoserver stop;fi
	rm -fr bin include lib local share develop-eggs downloads eggs parts .installed.cfg .git/hooks/pre-commit var/tmp

.PHONY: libreoffice
libreoffice:  ## Starts a LibreOffice server daemon process using locally installed LibreOffice
	soffice '--accept=socket,host=localhost,port=2002;urp;StarOffice.ServiceManager' --nologo --headless --nofirststartwizard --norestore

.PHONY: test
test:
	if test -z "$(args)" ;then bin/$(test_suite);else bin/$(test_suite) -t $(args);fi

.PHONY: vc
vc:
	bin/versioncheck -rbo checkversion.html
