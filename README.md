# Canal de versões do Scanner de Livros

O app lê `versoes.json` deste branch no menu **Versões**:

- `estavel`: versão recomendada (o botão "Voltar para a estável" leva a ela);
- `estaveis`: todas as versões marcadas como estáveis;
- `minima`: o menu só mostra versões a partir desta;
- `notas`: texto curto que aparece em cada versão.

Este branch não gera versão nova: o build só roda em push na `main`.
