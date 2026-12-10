# Engenharia de Saúde · Gestão de Home Care

Sistema web para organizar pacientes, profissionais de enfermagem, escalas por hora e o financeiro do home care.

**Site publicado:** https://mdudanasci.github.io/engenharia-da-saude/
**Repositório:** https://github.com/mdudanasci/engenharia-da-saude

---

## Menu

| Área | O que faz |
| --- | --- |
| **Administrativo** | Abas com **Pacientes**, **Profissionais** e **Cadernos** (planilha livre + documentos escaneados) |
| **Financeiro** | Horas do mês × valor/hora, total a pagar por profissional, status pago/pendente, custo por paciente, CSV e PDF |
| **Escalas** | Grade de pacientes × dias do mês; clique em um dia para escalar profissionais, horários e observar conflitos |
| **Jurídico** | Estrutura inicial para contratos, termos, documentos e vencimentos |
| **Marketing** | Estrutura inicial para origem dos pacientes, parcerias e conteúdo |

O menu usa `#` na URL (`#financeiro`, `#scales`, `#patients`...), então dá para criar atalhos e favoritos.

---

## Como abrir localmente

1. Dê duplo clique em **`Abrir site.bat`**.
2. Ele inicia um servidor local (sem instalar nada) e abre `http://localhost:8765`.
3. Para encerrar, use **`Parar servidor.bat`**.

> O servidor é necessário para o modo PWA/offline funcionar. Abrir o `index.html` direto pelo disco também funciona, mas sem service worker.

---

## Escalas por hora

- Cada linha é um **paciente**; cada coluna é um **dia do mês**.
- Clique em qualquer dia para abrir a escala daquele dia.
- Escolha o profissional, o **início** e o **fim** do turno.
- `07:00 → 19:00` = 12h · `19:00 → 07:00` = 12h noturnas · `07:00 → 07:00` = 24h.
- O sistema bloqueia a mesma profissional em dois pacientes com horários sobrepostos.
- O valor de cada lançamento é **horas × valor/hora** do profissional.
- A escala pode ser impressa/exportada em PDF pelo botão **Imprimir / PDF**.

---

## Financeiro

- Usa as horas lançadas na escala do mês selecionado.
- **Valor/hora provisório: R$ 25,00** para novos profissionais. Ajuste em **Administrativo → Profissionais → editar** (ou no link “ajustar” da tabela).
- Profissionais antigos foram migrados automaticamente: `valor do plantão ÷ 12 = valor/hora` (ex.: R$ 180,00 por 12h → R$ 15,00/h).
- É possível marcar cada profissional como **pago** ou **pendente** no mês.
- Exporte em **CSV** ou gere o **fechamento em PDF** com linha de conferência e assinatura.

---

## Dados e backup

Tudo fica no **`localStorage` do navegador** (somente neste computador/navegador), inclusive os pagamentos marcados.

- **Configurações (engrenagem na barra lateral) → Baixar backup completo** gera um `.json`.
- **Restaurar backup** carrega o arquivo de volta.
- **Restaurar dados de exemplo** volta à demonstração.
- Os documentos escaneados ficam no **IndexedDB** e não entram no backup JSON.

> Use sempre o **mesmo endereço** para abrir o sistema. Endereços diferentes (localhost, domínio oficial, outro navegador) têm dados e login separados.

---

## Modo nuvem (Supabase)

Para a equipe ver e editar os mesmos dados em computadores diferentes:

1. Crie um projeto gratuito em [supabase.com](https://supabase.com).
2. Abra **SQL Editor** e rode o arquivo [`supabase/schema.sql`](supabase/schema.sql).
3. No sistema, abra **Configurações → Nuvem**, informe a **Project URL** e a **anon key** do projeto.
4. Clique em **Conectar**.

> **Segurança:** o app usa a `anon key` no navegador e as políticas do schema liberam leitura/escrita para o papel `anon`. Quem tiver a URL do site e a chave consegue acessar os dados. Use um projeto só para este sistema e não compartilhe a chave. Para vários perfis com permissões, o próximo passo é Supabase Auth + RLS por usuário.
>
> A sincronização é feita por um único registro (`app_state`, id = 1) com **última gravação vence**. Evite editar o mesmo mês em dois computadores ao mesmo tempo.

---

## Instalar como aplicativo (PWA)

Depois de publicado em HTTPS (ou em `localhost`):

- **Chrome/Edge no computador:** ícone de instalar na barra de endereço.
- **Android:** menu → “Instalar aplicativo”.
- **iPhone/iPad:** Compartilhar → “Adicionar à Tela de Início”.

O app abre sem a barra do navegador e continua funcionando offline depois da primeira visita. Para atualizar, basta publicar os arquivos e recarregar.

---

## Hospedar em um subdomínio

O site é 100% estático (HTML/CSS/JS), então funciona em qualquer hospedagem estática.

### GitHub Pages (como está hoje)

1. Envie os arquivos para a branch `main` do repositório.
2. Em **Settings → Pages**, use a branch `main` e a pasta `/ (root)`.
3. Para um subdomínio próprio (ex.: `sistema.seudominio.com.br`):
   - Crie um arquivo `CNAME` na raiz com o subdomínio (sem `https://`).
   - No DNS do domínio, crie um registro **CNAME** `sistema` apontando para `mdudanasci.github.io`.
   - Em **Settings → Pages → Custom domain**, informe o subdomínio e marque **Enforce HTTPS**.

### Netlify / Vercel

- **Netlify:** arraste a pasta do projeto no painel ou conecte o repositório. O `netlify.toml` já está pronto.
- **Vercel:** importe o repositório e publique como projeto estático (sem build).
- Em ambos, adicione o subdomínio em **Domains** e crie o CNAME indicado pelo painel.

> Ao trocar de endereço, os dados salvos no navegador **não migram**. Faça um backup JSON antes e restaure no novo endereço. Se for usar em equipe, conecte o Supabase antes de divulgar o link.

---

## Estrutura

```
engenharia-da-saude/
├── index.html              # estrutura, ícones e menu
├── manifest.json           # PWA (nome, ícones, atalhos)
├── robots.txt              # sistema interno (não indexar)
├── sw.js                   # service worker (offline)
├── netlify.toml
├── assets/
│   ├── app.js              # dados, telas, escalas, financeiro, impressão
│   ├── styles.css          # design system
│   ├── escala.css          # grade de escalas, cadernos e calendário
│   ├── login.css
│   ├── print.css           # impressão da escala
│   ├── icon-192.png · icon-512.png · icon-maskable-512.png
│   ├── apple-touch-icon.png
│   ├── favicon.png
│   └── logo.png
├── supabase/
│   └── schema.sql          # tabela e políticas do modo nuvem
├── servidor.ps1            # servidor local (PowerShell, sem instalação)
├── Abrir site.bat
└── Parar servidor.bat
```

---

## Próximos passos sugeridos

- Adicional noturno / feriado e regras de folga no financeiro.
- Contratos e checklist de documentos no Jurídico.
- Origem do paciente e indicadores de captação no Marketing.
- Supabase Auth com perfis (administração, coordenação, profissional).
- Confirmação de plantão pela profissional e notificações.

© Engenharia de Saúde · Home Care
