# foto dei modelli su richiesta: Codex scrive req/NOME.txt con FILE:SET:COLONNE, qui nasce sheets/SET.png
cd $1; export ART=$1/art OUT=$1/sheets NODE_PATH=$(npm root -g)
until [ -f STOP ]; do for f in req/*.txt; do [ -f "$f" ] || continue; a=$(tr -dc 'A-Za-z0-9_:. \n' < "$f" | tr '\n' ' '); mv "$f" "${f%.txt}.run"; timeout 150 node $2/sheet2.cjs $a > "${f%.txt}.done.tmp" 2>&1; mv "${f%.txt}.done.tmp" "${f%.txt}.done"; rm -f "${f%.txt}.run"; done; sleep 1; done
