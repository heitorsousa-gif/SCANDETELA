# Scanner de Livros

App Android, gratuito, para digitalizar livros didáticos inteiros (200 a 300 páginas) com o
celular, sem limite de capturas e sem perder fotos. Gera PDF leve e legível e envia direto
para o Google Drive pelo menu de compartilhar do Android.

## Instalar (só na primeira vez)

1. No celular, abra a página **Releases** deste repositório
   (https://github.com/heitorsousa-gif/SCANDETELA/releases/latest).
2. Toque em `scanner-de-livros.apk` para baixar e depois abra o arquivo.
3. O Android pede para "permitir instalar apps desta fonte": permita e instale.
4. Na primeira foto, permita o uso da câmera.

## Atualizações

O app se atualiza sozinho. Ao abrir, ele consulta a versão mais recente publicada aqui,
baixa em segundo plano e aplica na próxima vez que for aberto (ou na hora, pelo botão
**Atualizar agora** da tela inicial). As fotos guardadas não são afetadas, e se uma
versão nova não abrir direito o app volta sozinho para a anterior.

Só quando muda a parte Android do app (raro) aparece o aviso para baixar e instalar o
APK novo, por cima do atual, também sem perder fotos.

Não desinstale o app nem use "Limpar dados" antes de exportar o PDF: isso apaga as fotos.

## Usar

1. **Novo livro**: dê um nome (ex.: "DIA Lab 6º e 7º ano"). Dá para voltar a ele outro dia.
2. **Fotografar**: celular no suporte, livro bem iluminado. O contorno verde mostra a
   página encontrada; toque na imagem para focar num ponto. Toque no botão grande.
   - **Automático**: tira a foto quando você vira a página e a imagem para.
   - **Por tempo**: uma foto a cada X segundos.
   - **Página dupla**: fotografa o livro aberto e separa esquerda e direita.
3. **Revisar**: toque numa página para ver em tamanho real, apagar, refazer, girar, mudar
   de posição ou inserir páginas esquecidas.
4. **PDF**: gera o arquivo (em partes de até 45 MB, ajustável); toque em
   **Compartilhar** e escolha **Drive**.

Cada foto é gravada no aparelho no momento em que é tirada, e a tela fica ligada enquanto
o app está aberto. Se o app fechar, abra de novo e continue de onde parou.

## Como funciona

Tudo roda no celular, sem internet (a internet só é usada para buscar atualizações):

- detecção da página: uma rede neural pequena (`www/pagenet.bin`, 143 mil parâmetros) marca
  a região da folha e o OpenCV encaixa os cantos nas bordas reais; depois, correção de
  perspectiva (OpenCV 4.12, licença Apache 2.0);
- página dupla com o livro deitado ou de cabeça para baixo: outra rede pequena
  (`www/orinet.bin`, 12 mil parâmetros) olha pedaços do texto e diz o giro que falta;
  o app gira a foto, refaz o contorno e só então separa as duas páginas;
- borda curva: a faixa de mesa ou teclado que sobra no alto e no pé da página (a folha se
  curva perto da lombada) é achada e a página é esticada até a borda real do papel;
- remoção de sombras e luz desigual, papel branco e texto escuro, preservando
  ilustrações coloridas; nitidez leve e compressão JPEG;
- PDF montado com os JPEG sem recompressão, em partes.

```
www/                 o app (telas, câmera, tratamento de imagem, PDF)
  app.js             telas, câmera, captura automática, revisão, exportação, atualização
  db.js              armazenamento (IndexedDB)
  worker.js          tratamento de imagem em segundo plano (OpenCV)
  pagenet.js/.bin    rede neural que acha a página na foto
  orinet.js/.bin     rede neural que acha o lado de cima do texto (página dupla)
  pdf.js             gerador de PDF
android/             projeto Android (Capacitor)
native-level         nível da parte Android: aumente quando mudar algo em android/
                     ou adicionar um plugin nativo, para o app pedir o APK novo
.github/workflows/   publica uma versão a cada push na main
```

### Créditos dos dados de treino da rede

A rede foi treinada com fotos sintéticas, fotos do livro e com o conjunto SmartDoc 2015
(desafio 1), licença Creative Commons Atribuição 4.0: J.-C. Burie, J. Chazalon,
M. Coustaty, S. Eskenazi, M. M. Luqman, M. Mehri, N. Nayef, J.-M. Ogier, S. Prum e
M. Rusiñol, "ICDAR2015 Competition on Smartphone Document Capture and OCR (SmartDoc)",
ICDAR 2015. https://github.com/jchazalon/smartdoc15-ch1-dataset

### Publicar uma versão

Faça push na branch `main`. O GitHub Actions compila o APK, monta o `web.zip` e cria a
versão `1.<native-level>.<número do build>` na página de Releases. Os celulares pegam a
atualização sozinhos.

### Assinatura do APK

Toda versão sai assinada com a mesma chave, para instalar por cima da anterior. A chave fica no
segredo `CHAVE_SCANNER` do GitHub (Settings > Secrets and variables > Actions), nunca no
repositório. Guarde uma cópia no seu gerenciador de senhas: sem ela não dá para atualizar o app
de quem já instalou.

Para criar uma chave, rode isto no [Cloud Shell](https://shell.cloud.google.com) e copie a linha
inteira que aparecer (começa com letras e números, tem um `:` no meio):

```bash
S=$(openssl rand -hex 24); cd "$(mktemp -d)" && openssl req -x509 -newkey rsa:4096 -nodes -days 10950 -subj "/CN=Scanner de Livros" -keyout k -out c 2>/dev/null && openssl pkcs12 -export -name scanner -inkey k -in c -out p -passout pass:$S && echo "$S:$(base64 -w0 p)"; rm -f k c p
```

A chave usada até dezembro de 2026 ficou exposta no histórico e foi aposentada. Quem instalou o
app antes disso precisa exportar os PDFs, desinstalar e instalar de novo.
