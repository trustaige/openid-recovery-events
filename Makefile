SOURCES ?= $(wildcard *.md)
XML = $(filter-out README.xml,$(SOURCES:.md=.xml))

all: $(XML:.xml=.html) $(XML:.xml=.txt)

%.xml: %.md
	kramdown-rfc2629 $< > $@

%.html: %.xml
	xml2rfc --html $< -o $@

%.txt: %.xml
	xml2rfc $< -o $@

clean:
	rm -f *.xml *.html *.txt

.PHONY: all clean

-include local.mk
