# RDO 360 · PC 399

Site do RDO 360 (Experience Builder) das Obras executivas do Lote 03, publicado pelo GitHub Pages em
https://efficosaneamento.github.io/rdo-360/

| Pasta | App | Páginas |
|---|---|---|
| `app/` | PC 399 - RDO (app 6 do builder local) | Visão Executiva · Mapa da Obra · Produção · RDOs · Operação · Validação |

## Segurança
- **Este repositório não contém dados.** Tem só o código do site (HTML/JS gerados pelo Experience Builder).
- Os RDOs ficam em itens **privados** do ArcGIS Online (efficoutilities). Sem login, as páginas abrem vazias.
- O login usa um aplicativo OAuth do ArcGIS (clientId público por natureza) que só aceita redirecionamento para
  `efficosaneamento.github.io`. O clientId fica em `atualizar-site.ps1`.
- Não coloque aqui planilhas, exportações, tokens ou senhas.

## Como atualizar
1. No Experience Builder local (`C:\exb`), ajuste o app 6 e clique em **Publicar**.
2. Gere o build de produção: `npm run build:for-download` em `C:\exb\client`.
3. Rode `powershell -ExecutionPolicy Bypass -File .\atualizar-site.ps1` (substitui a pasta `app/` e guarda a versão anterior).
4. `git add -A && git commit -m "Atualização" && git push`.

Código-fonte do widget: `C:\exb\client\your-extensions\widgets\rdo-pc399` e `shared-code\pc399.ts`
(usa também `shared-code\pc392.ts`, `ui-pc392.tsx` e `pc403.ts`).