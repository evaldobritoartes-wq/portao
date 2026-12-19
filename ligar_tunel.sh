#!/data/data/com.termux/files/usr/bin/bash
# Liga o tunel da Cloudflare, descobre o endereco novo e atualiza o portao no GitHub.
termux-wake-lock 2>/dev/null
cd ~/portao || exit 1
rm -f ~/tunel.log
cloudflared tunnel --url http://localhost:3000 > ~/tunel.log 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null' EXIT INT TERM
URL=""
for i in $(seq 1 40); do
  URL=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' ~/tunel.log | head -1)
  [ -n "$URL" ] && break
  sleep 1
done
if [ -z "$URL" ]; then echo "Nao achei o endereco do tunel. Veja ~/tunel.log"; exit 1; fi
echo "{\"url\":\"$URL\"}" > endereco.json
git add -A
git commit -q -m "novo endereco"
if git push -q -u origin HEAD; then echo "Portao atualizado. Endereco atual: $URL"; else echo "Falhou o envio ao GitHub, mas o tunel esta no ar: $URL"; fi
echo "Tunel rodando. Para parar: segure CTRL e aperte C."
wait $PID
