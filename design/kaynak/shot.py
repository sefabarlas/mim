import sys
from playwright.sync_api import sync_playwright
u,o,w,h=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4])
with sync_playwright() as p:
    b=p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--no-sandbox','--allow-file-access-from-files']); pg=b.new_page(viewport={'width':w,'height':h})
    pg.on('console',lambda m:print('console',m.text)); pg.on('pageerror',lambda e:print('ERR',e))
    pg.goto('file://'+u); pg.wait_for_timeout(500); pg.screenshot(path=o,full_page=len(sys.argv)>5); b.close()
