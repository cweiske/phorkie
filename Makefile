version = 0.10.0
pharfile = dist/phorkie-$(version).phar
bz2file  = dist/phorkie-$(version).tar.bz2

.PHONY: docs lib phar release zip

release: do-not-overwrite phar zip docs
	@echo ""
	@echo "Generated release files:"
	@echo "- $(bz2file)"
	@echo "- $(pharfile)"

force-release: delete release # delete generated files, then release

delete: # delete generated files
	rm $(bz2file) || true
	rm $(pharfile) || true
	rm -rf lib || true

do-not-overwrite: # fail when the files exist already
	@echo "Checking if release files exist already."
	@echo 'If they exist and you want to rebuild, use "force-release"'
	test ! -f $(bz2file)
	test ! -f $(pharfile)

docs:
	mkdir -p dist/docs/
	rst2html NEWS.rst   dist/docs/NEWS.html
	rst2html README.rst dist/docs/README.html

dist:
	mkdir dist

lib:
	composer install --no-dev

phar: dist lib #create .phar file
	mkdir -p build/phar
	php scripts/build-rewritemap.php
	rsync -a --executability --delete --delete-excluded \
	    --include '/ChangeLog' \
	    --include '/LICENSE' \
	    --include '/README.rst' \
	    \
	    --include '/data/' \
	    --exclude '/data/cache/**' \
	    --exclude '/data/config.php' \
	    --include '/data/**' \
	    \
	    --include '/lib/' \
	    --exclude '/lib/**/.git/' \
	    --exclude '/lib/**/.github/' \
	    --exclude '/lib/**/doc/' \
	    --exclude '/lib/**/docs/' \
	    --exclude '/lib/**/examples/' \
	    --exclude '/lib/**/scripts/' \
	    --exclude '/lib/**/test/' \
	    --exclude '/lib/**/tests/' \
	    --exclude '/lib/**/.editorconfig' \
	    --exclude '/lib/**/.gitignore' \
	    --exclude '/lib/**/.scrutinizer.yml' \
	    --exclude '/lib/**/.travis.yml' \
	    --exclude '/lib/**/build.properties*' \
	    --exclude '/lib/**/build.xml' \
	    --exclude '/lib/**/BUGS' \
	    --exclude '/lib/**/CHANGELOG' \
	    --exclude '/lib/**/CHANGELOG.md' --exclude '/lib/**/Changelog.md' \
	    --exclude '/lib/**/composer.json' \
	    --exclude '/lib/**/generate_package_xml.php' \
	    --exclude '/lib/**/LICENSE' --exclude '/lib/**/License.md' \
	    --exclude '/lib/**/LICENCE' \
	    --exclude '/lib/**/README*' --exclude '/lib/**/Readme*' \
	    --exclude '/lib/**/package.xml' \
	    --exclude '/lib/**/phpcs*.xml' \
	    --exclude '/lib/**/phpunit.xml*' \
	    --exclude '/lib/**/phpunit-bootstrap.php' \
	    --exclude '/lib/**/THANKS' \
	    --exclude '/lib/**/TODO' \
	    --exclude '/lib/geshi/geshi/contrib/' \
	    --exclude '/lib/pear/pager/example.php' \
	    --include '/lib/**' \
	    \
	    --include '/scripts/' --include '/scripts/**' \
	    --include '/src/' --include '/src/**' \
	    \
	    --include '/www/' \
	    --exclude '/www/*.phar' \
	    --exclude '/www/**/*.phar' \
	    --exclude '/www/repos/**' \
	    --include '/www/**' \
	    \
	    --exclude '*' \
	    . build/phar/

	cd build/phar/ \
	    && php -d phar.readonly=0 $$(which phar) pack \
	        -f ../../$(pharfile) \
	        -a phorkie.phar \
	        -c none \
	        -h sha1 \
	        -s src/stub-phar.php \
	        .

zip: dist #create .tar.bz2
	mkdir -p build/phorkie-$(version)
	rsync -a --executability --delete --delete-excluded\
	    --include '/ChangeLog' \
	    --include '/LICENSE' \
	    --include '/README.rst' \
	    --include '/composer.json' --include '/composer.lock' \
	    \
	    --include '/data/' \
	    --exclude '/data/cache/**' \
	    --exclude '/data/config.php' \
	    --include '/data/**' \
	    \
	    --include '/scripts/' --include '/scripts/**' \
	    --include '/src/' --include '/src/**' \
	    \
	    --include '/www/' \
	    --exclude '/www/*.phar' \
	    --exclude '/www/**/*.phar' \
	    --exclude '/www/repos/**' \
	    --include '/www/**' \
	    \
	    --exclude '*' \
	    . build/phorkie-$(version)/

	cd build && tar --create --bzip2 --verbose \
	    --file ../$(bz2file) \
	    phorkie-$(version)/

	rm -r build/phorkie-$(version)/
