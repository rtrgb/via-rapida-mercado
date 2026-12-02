# Via Rápida Mercado

Sistema Web da Via Rápida Mercado (Balneário Camboriú, SC): mostra aos clientes se tem pão francês no balcão, avisa por e-mail quando sai uma fornada, permite reservar e dá à loja um painel com relatórios de vendas.

Projeto de extensão da disciplina de Programação Web, Univali, 2026. Autor: Gabriel Almeida Buzzi. Orientador: Prof. Dr. Jhonatan Alves.

## Links

| | Endereço |
| --- | --- |
| Site (clientes) | https://rtrgb.github.io/via-rapida-mercado/ |
| Painel da loja | https://rtrgb.github.io/via-rapida-mercado/login.html |
| Repositório | https://github.com/rtrgb/via-rapida-mercado |

O front-end está no GitHub Pages e o back-end no Supabase. O navegador fala direto com o Supabase pela biblioteca `supabase-js`, usando a URL do projeto e a chave pública (anon) que estão em `js/config.js`. O que o visitante pode fazer é limitado pelas regras de acesso do banco (RLS e funções); o resto exige login da loja. O e-mail do aviso sai por uma Edge Function do Supabase (`avisar`), que chama o Brevo.

## Sobre a Via Rápida Mercado

Mercado de bairro (MEI) na Rua 1400, 429, Balneário Camboriú (SC), em frente à Paróquia Santa Inês, aberto das 6h às 22h. O pão francês feito na loja é o produto mais procurado, e o problema levantado com a dona foi que o cliente vinha até a loja sem saber se ainda tinha pão. O sistema mostra a situação do balcão em tempo real, avisa por e-mail quando sai fornada, deixa reservar e dá à loja controle de fornadas, vendas e desperdício.

## Tecnologias

- **Front-end:** HTML, CSS e JavaScript, sem framework. Hospedado no GitHub Pages.
- **Back-end:** [Supabase](https://supabase.com) (PostgreSQL, autenticação, regras de acesso por linha, tempo real e Edge Functions), plano gratuito.
- **E-mail:** [Brevo](https://www.brevo.com), plano gratuito (300 e-mails por dia).

## Estrutura

```
index.html                  página pública "Tem pão?"
aviso.html                  inscrição para o aviso por e-mail
cancelar.html               cancelamento do aviso (link do e-mail)
reserva.html                reserva e código de retirada
minha-reserva.html          cliente consulta, altera ou cancela a própria reserva
login.html                  entrada da loja
senha.html                  esqueci a senha: pede o link e cria a senha nova
painel.html                 painel: situação, fornadas, vendas e próxima fornada
reservas.html               reservas do dia
relatorios.html             relatórios de vendas, gráficos, horários de pico e CSV
qrcode.html                 cartaz com QR Code para imprimir
css/style.css               estilos
logo/                       logo, ícones e imagem da prévia do link (WhatsApp)
js/config.js                URL e chave pública do Supabase
js/db.js                    conexão com o Supabase usada pelas páginas
js/disponibilidade.js       leitura da situação e atualização em tempo real
js/aviso.js, js/cancelar.js, js/reserva.js, js/minha-reserva.js
js/auth.js                  sessão da loja (protege o painel)
js/login.js, js/senha.js, js/painel.js, js/reservas.js, js/relatorios.js, js/qrcode.js
supabase/schema.sql         script do banco: tabelas, regras, funções e permissões
supabase/seed-demo.sql      dados de demonstração (14 dias), só para teste local
supabase/functions/avisar/  envio do aviso "tem pão" por e-mail (Edge Function)
supabase/functions/avisar/.env.example  variáveis (secrets) da função
```

Front-end na raiz (páginas, `css/`, `js/`, `logo/`); back-end em `supabase/` (banco e função de e-mail).

## Como rodar localmente

Não há dependências para instalar nem build: são páginas estáticas. Só é preciso Node.js para o servidor local (ou qualquer outro servidor estático).

```bash
git clone https://github.com/rtrgb/via-rapida-mercado.git
cd via-rapida-mercado
npx serve .          # abre em http://localhost:3000
```

1. Crie um projeto gratuito em https://supabase.com.
2. No Supabase, abra **SQL Editor**, cole todo o conteúdo de `supabase/schema.sql` e clique em **Run**. O script pode ser rodado mais de uma vez.
3. Em **Authentication > Sign In / Providers**, desative o cadastro público ("Allow new users to sign up"). Só a loja terá contas, criadas em **Authentication > Users > Add user**.
4. Copie a **Project URL** (botão **Connect**) e a chave **anon** (**Project Settings > API Keys > Legacy API keys**) para `js/config.js`.
5. Sirva a pasta com qualquer servidor estático, por exemplo `npx serve .` ou a extensão Live Server do VS Code, e abra `index.html`.

Para entrar no painel (`login.html`), crie o usuário da loja em **Authentication > Users > Add user** (marque "Auto Confirm User").

### Esqueci a senha

1. Em **Authentication > URL Configuration**, coloque o endereço do site em **Site URL** e adicione em **Redirect URLs** o endereço de `senha.html`: `https://rtrgb.github.io/via-rapida-mercado/senha.html` (e `http://localhost:3000/senha.html` para testar localmente).
2. O e-mail padrão do Supabase só envia para membros do projeto e poucas vezes por hora. Para a conta da loja, use o Brevo: em **Authentication > Emails > SMTP Settings**, ative o SMTP próprio com host `smtp-relay.brevo.com`, porta `587`, o login e a chave SMTP do Brevo (**Settings > SMTP & API > SMTP**) e o remetente verificado.
3. Em **Authentication > Emails > Templates > Reset Password**, troque o texto para português. Assunto: `Via Rápida Mercado: criar senha nova`. Corpo: `<p>Para criar uma senha nova no painel, abra o link: <a href="{{ .ConfirmationURL }}">criar senha nova</a></p><p>Se não foi você, ignore este e-mail.</p>`

O link vale uma vez e expira em 1 hora. Ao salvar a senha nova, a loja entra direto no painel.

### Popular o banco

- `schema.sql` já cria o produto "Pão francês" (próxima fornada 07:30).
- Para ver os relatórios com dados, rode `supabase/seed-demo.sql` no SQL Editor: cria 14 dias de fornadas, vendas e reservas retiradas. **Só em um banco de teste**: o script se recusa a rodar se já houver fornadas.
- Para testar a página com pão disponível, entre no painel e registre uma fornada.

### Variáveis de ambiente

| Onde | Variável | O que é |
| --- | --- | --- |
| `js/config.js` | `SUPABASE_URL` | URL do projeto Supabase (pública) |
| `js/config.js` | `SUPABASE_ANON_KEY` | chave anon (pública por natureza; a proteção está no RLS) |
| Secrets da Edge Function | `BREVO_API_KEY`, `BREVO_SENDER_EMAIL`, `SITE_URL` | ver `supabase/functions/avisar/.env.example` |

A `service_role` e a chave do Brevo nunca vão para o código.

### Usuário de teste

O painel controla os dados reais da loja, por isso as credenciais de demonstração não ficam neste repositório público: foram enviadas ao professor junto com a entrega. Para rodar localmente, crie o seu usuário em **Authentication > Users > Add user** (marque "Auto Confirm User").

### Envio de e-mail (opcional para rodar localmente)

1. Crie uma conta no Brevo, verifique um remetente (**Settings > Senders**) e gere uma chave em **Settings > SMTP & API > API Keys**.
2. No Supabase, em **Edge Functions > Secrets**, crie `BREVO_API_KEY` (a chave) e `BREVO_SENDER_EMAIL` (o e-mail do remetente). Se o site não estiver no endereço padrão, crie também `SITE_URL`.
3. Em **Edge Functions > Deploy a new function > Via Editor**, crie a função `avisar` com o conteúdo de `supabase/functions/avisar/index.ts`.

O painel chama a função quando sai uma fornada ou quando a loja marca "tem pão". O banco libera um envio por vez que o pão fica disponível, com pelo menos 30 minutos entre envios. As chaves do Brevo e a `service_role` ficam só nos secrets do Supabase, nunca no código.

## Publicação

O front-end é publicado pelo GitHub Pages (Settings > Pages > Branch: `main`, pasta `/`). O banco fica no Supabase. A chave anon é pública por natureza; a proteção dos dados está nas regras de acesso do `schema.sql`: o visitante só consegue ler a disponibilidade, se inscrever, reservar e consultar, alterar ou cancelar a própria reserva (pelo e-mail ou telefone usado nela). Todo o resto exige login da loja.

## Regras de negócio implementadas no banco

| Regra | Onde |
| --- | --- |
| Balcão = fornada atual (feitos + sobra) - vendas - reservas ativas (RN02) | `calc_balcao` |
| Acabou quando o balcão zera (RN03) | gatilho de `venda` |
| Reserva só com estoque e de 1 a 10 pães (RN05, RN06) | `criar_reserva` |
| Reserva expira 60 min após a fornada, ou após a reserva se ela for feita depois (RN07) | `prazo_reserva` e `expirar_reservas`; o prazo volta em `criar_reserva` |
| Cliente consulta, altera (1 a 10, com estoque) ou cancela a reserva | `minhas_reservas`, `alterar_reserva`, `cancelar_reserva` |
| Aviso de situação não confirmada após 2 h (RN11) | `disponibilidade` |
| Não vender mais do que há no balcão | gatilho `venda_check` |
| Desfazer venda: se tinha zerado o balcão, volta a ter pão | gatilho `venda_delete` |
| Corrigir fornada: nunca menos do que já saiu | gatilhos `fornada_check` e `fornada_update` |
| Nova fornada guarda separado os pães feitos e a sobra da anterior (somada ao balcão ou descartada) | `nova_fornada`, colunas `sobra` e `descarte` |
| Cancelamento da inscrição apaga os dados (RN10) | `cancelar_inscricao` |
| Um aviso por e-mail por vez que o pão fica disponível (RF07) | `reivindicar_aviso` |
| Vendas = balcão + reservas retiradas, por dia e hora (RF16 a RF19) | `relatorio_vendas` |
| Produção e descarte por dia (pães feitos e sobras não somadas) | `relatorio_producao` |

## Andamento

- [x] Banco de dados, regras de acesso e funções públicas
- [x] Página pública "Tem pão?" com tempo real
- [x] Inscrição e cancelamento do aviso por e-mail
- [x] Envio do e-mail quando sai a fornada
- [x] Reserva e confirmação
- [x] Login e painel do vendedor
- [x] Reservas do dia
- [x] Relatórios
- [x] QR Code
- [x] Revisão antes da apresentação: desfazer venda, corrigir fornada, avisos do e-mail, login, painel no celular
- [x] Minha reserva (cliente consulta, altera e cancela)
- [x] Ajustes visuais: quadro "Tem pão?" colorido, ícone, prévia do link, login, tabelas e espaçamentos
- [x] Painel explicado na tela e nova fornada com sobras separadas (feitos, sobra e descarte)
- [x] Relatório de produção e descarte (tela e CSV)
- [x] Logo da Via Rápida Mercado (cabeçalho, ícones, prévia do link e cartaz do QR Code)
- [x] Esqueci a senha no login (link por e-mail e senha nova)
- [x] Todos os erros em português; sessão expirada volta ao login com aviso
- [x] README de entrega: links, variáveis de ambiente, dados de demonstração e usuário de teste
- [x] Apresentação para a dona (30/11/2026): questionário com nota 10 e e-mail de feedback enviado ao professor
- [ ] Entrega final (02/12/2026)

### Próximos passos

- Ideias para depois do feedback da dona:
  - limitar a quantidade da reserva ao que há no balcão;
  - esconder a "Próxima fornada" quando o horário já passou;
  - buscar reserva pelo código em "Reservas do dia";
  - botão "Confirmar que ainda tem pão" (evita o aviso de 2 h sem mandar outro e-mail);
  - reservas da próxima fornada que somam mais do que a fornada tem.
- Avaliado e deixado de fora por enquanto:
  - aviso pelo WhatsApp: a API oficial pede conta Meta Business, número próprio, modelos aprovados e custo por mensagem; as APIs não oficiais arriscam bloquear o número da loja;
  - aviso por SMS: daria para mandar pelo Brevo, mas cobra créditos por mensagem. O aviso continua só por e-mail.
