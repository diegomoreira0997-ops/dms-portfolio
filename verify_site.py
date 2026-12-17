"""Local reference and section validation; Python standard library only."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
import subprocess

ROOT = Path(__file__).resolve().parent

class Page(HTMLParser):
    def __init__(self, text):
        super().__init__()
        self.ids, self.links, self.resources, self.errors = [], [], [], []
        self.sections = 0
        self.feed(text)

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if 'id' in attrs:
            self.ids.append(attrs['id'])
        if tag == 'section':
            self.sections += 1
        if tag == 'a' and attrs.get('href'):
            self.links.append(attrs['href'])
        for key in ('src', 'href'):
            if attrs.get(key):
                self.resources.append(attrs[key])

    def handle_endtag(self, tag):
        if tag == 'section':
            self.sections -= 1
            if self.sections < 0:
                self.errors.append('Unmatched section closing tag')

def check(path):
    page = Page(path.read_text(encoding='utf-8-sig'))
    assert not page.errors and page.sections == 0, (path, page.errors)
    assert len(page.ids) == len(set(page.ids)), f'Duplicate IDs: {path}'
    for link in page.resources:
        parts = urlsplit(link)
        if parts.scheme or parts.netloc:
            continue
        if parts.path:
            assert (path.parent / unquote(parts.path)).exists(), f'Missing resource: {link}'
        elif parts.fragment:
            assert parts.fragment in page.ids, f'Broken anchor: {link}'
    return page

current = check(ROOT / 'index.html')
check(ROOT / 'projects/storage-insight/demo/relatorio.html')
baseline = subprocess.check_output(['git', 'show', 'HEAD:index.html'], cwd=ROOT).decode('utf-8-sig')
original = Page(baseline)
old_project_links = {link for link in original.links if urlsplit(link).scheme in ('http', 'https', 'mailto')}
assert old_project_links <= set(current.links), 'An existing external project/contact link was removed'
assert 'em transição de carreira para dados' not in (ROOT / 'index.html').read_text(encoding='utf-8')
print('PASS: sections, unique IDs, local assets, internal links, demo and existing external links.')
