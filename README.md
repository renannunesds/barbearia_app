# 📱 BarberApp: Sistema Mobile para Agendamento e Gestão de Barbearia

---

## 👥 Membros do Grupo

- **Daniel Francisco de Maria da Fonseca Rincon**
- **Renan Nunes de Souza**
- **Ryan Victor Carvalho de Oliveira**

---

## 🎯 Descrição do Problema e Objetivo

No dia a dia de uma barbearia, o controle manual de horários (via caderno ou mensagens de texto) gera conflitos de agenda, esquecimentos, dificuldade para calcular valores de múltiplos serviços e falta de visibilidade sobre o status dos pagamentos.

Para solucionar esse problema, o **BarberApp** foi desenvolvido como um aplicativo multiplataforma em **Flutter (Dart)** que atua como front-end consumindo uma API RESTful em **Spring Boot**. O sistema automatiza e centraliza o agendamento de serviços, a gestão de catálogo e o controle financeiro, atendendo dois perfis principais:

- **Clientes:** Podem escolher o barbeiro, selecionar um ou mais serviços, visualizar horários disponíveis, acompanhar seu histórico, cancelar reservas e realizar pagamentos.
- **Barbeiros:** Têm acesso à agenda diária sincronizada com o status de pagamento de cada atendimento, além de poderem gerenciar seus serviços e o catálogo de produtos/serviços.

---

## ⚙️ Requisitos

**Requisitos Funcionais (RF):**

- **RF01 (Usuários):** O aplicativo suporta o cadastro e autenticação segregados entre `Clientes` e `Barbeiros`, compartilhando atributos comuns de acesso.
- **RF02 (Catálogo):** O aplicativo permite a visualização e gestão do catálogo de `Serviços` (com preço e tempo de duração) e `Produtos` (com controle de estoque).
- **RF03 (Agendamentos):** O aplicativo permite criar reservas vinculando Cliente, Barbeiro e múltiplos Serviços em datas e horários específicos, com cálculo dinâmico do valor total.
- **RF04 (Validação):** O aplicativo reflete o bloqueio automático de horários caso o Barbeiro solicitado já possua um atendimento registrado no mesmo dia e horário.
- **RF05 (Financeiro):** O aplicativo processa pagamentos via Pix, Cartão ou Dinheiro. Pagamentos digitais marcam o status financeiro como `PAGO` mantendo o agendamento como `AGENDADO` até o atendimento; pagamentos em dinheiro iniciam como `PENDENTE`.
- **RF06 (Segurança):** O aplicativo bloqueia tentativas de processar pagamento para agendamentos que estejam com o status `CANCELADO`.

**Requisitos Não Funcionais (RNF):**

- **RNF01 (Tecnologia Front-end):** Construído com o framework Flutter e linguagem Dart.
- **RNF02 (Comunicação HTTP):** Comunicação assíncrona com a API Spring Boot via requisições HTTP utilizando JSON.
- **RNF03 (Interface e UX):** Interface baseada no Material Design, com navegação intuitiva por abas (`BottomNavigationBar`) e feedback visual de carregamento/erros.

---

## 📊 Diagramas

A arquitetura e o fluxo de dados da aplicação foram modelados através dos seguintes diagramas:

1. **Mapa de Navegação (Fluxo de Telas):** Ilustra o roteamento do utilizador, ramificando o acesso e as ações entre a área do Cliente e o Painel do Barbeiro.
   <img width="1212" height="852" alt="Diagrama sem nome drawio (7)" src="https://github.com/user-attachments/assets/db27b91d-cb8a-43df-a4a5-06b11fa01d63" />

2. **Diagrama de Classes (Modelos Front-end):** Mapeia os DTOs, heranças de perfil e enumeradores estruturados no Flutter/Dart.
   <img width="1572" height="1032" alt="Diagramajunio1 drawio (1)" src="https://github.com/user-attachments/assets/d260176e-2d8e-49fd-91d9-8d30202066e1" />

3. **Diagrama Entidade-Relacionamento (DER):** Representa a estrutura de dados, relacionamentos de domínio e as entidades consumidas via API.
   
   <img width="412" height="1522" alt="Diagrama sem nome drawio (6)" src="https://github.com/user-attachments/assets/9934c06a-bc92-4d85-a53a-2f9489c159a2" />

---

## 🏗️ Projeto e Arquitetura

O front-end foi estruturado seguindo o padrão **MVVM (Model-View-ViewModel)**, garantindo separação de responsabilidades, facilidade de manutenção e testabilidade:

- **`models/`:** Classes de domínio (`Agendamento`, `Barbeiro`, `Servico`, `Pagamento`, `Usuario`, etc.) responsáveis pela serialização/desserialização de JSON.
- **`services/`:** Camada de comunicação HTTP (`ApiClient`, `AgendamentoService`, `BarbeiroService`, `PagamentoService`, etc.) que realiza as chamadas REST (`GET`, `POST`, `PUT`, `DELETE`) para a API Spring Boot.
- **`repositories/`:** Camada intermediária que coordena a origem dos dados, integrando o `CacheService` (cache em memória) com os `Services` da API.
- **`viewmodels/`:** Gerenciadores de estado baseados em `ChangeNotifier` (`Provider`), controlando estados de carregamento (`isLoading`), mensagens de erro e regras de interface.
- **`views/`:** Telas do aplicativo divididas por perfil (`auth/`, `cliente/`, `barbeiro/`), responsáveis apenas pela renderização visual e interação com o usuário.

---

## 💻 Explicação da Implementação

Durante o desenvolvimento, os principais pontos técnicos implementados foram:

- **Gerenciamento de Estado com Provider:** As `Views` escutam as `ViewModels` via `context.watch` e disparam ações via `context.read`, evitando lógica de negócio dentro dos widgets.
- **Agendamento com Múltiplos Serviços:** O fluxo de criação de agendamento permite selecionar vários serviços simultaneamente para um mesmo barbeiro. O front-end envia os IDs para a API (`@ManyToMany`), que calcula o valor total e retorna o resumo consolidado.
- **Sincronização de Pagamentos e Agenda:** O módulo de pagamento trata atualizações de registros existentes sem duplicidade. Na agenda do barbeiro, o `BarbeiroService` busca e mescla o `statusPagamento` atualizado diretamente da API de pagamentos, garantindo consistência entre a visão do cliente e a do profissional.
- **Controle de Cache:** O `CacheService` evita requisições repetidas desnecessárias, sendo invalidado ou ignorado (`forceRefresh: true`) em telas críticas como a de *Novo Agendamento*, garantindo que alterações no perfil dos barbeiros reflitam imediatamente.

---

## 🛠️ Organização da Equipe

- **Renan Nunes de Souza** — *Telas de Login, Cadastro, Home do Cliente e Perfil do Usuário; estrutura base do projeto, roteamento de navegação e camada central de comunicação HTTP.*
- **Daniel Francisco de Maria da Fonseca Rincon** — *Módulo de Agendamento (calendário, seleção de múltiplos serviços e horários), Histórico do Cliente e Processamento de Pagamentos.*
- **Ryan Victor Carvalho de Oliveira** — *Módulo do Barbeiro (painel de agenda diária e atualização de status) e Telas de Gestão do Catálogo (Produtos e Serviços).*

---

## 🚀 Demais Informações Importantes

### Tecnologias Utilizadas
- **Front-end:** Flutter (Dart), `provider`, `http`.
- **Back-end:** Java, Spring Boot, Spring Data JPA, MapStruct, MySQL.

### Como Executar o Projeto
1. **Back-end (API Spring Boot):**
   - Clone o repositório da API, configure as credenciais do MySQL no arquivo `application.properties` e execute a aplicação via IntelliJ IDEA ou Maven (`./mvnw spring-boot:run`).
   - A API estará disponível por padrão em `http://localhost:8080`.
2. **Front-end (Flutter):**
   - Na pasta do projeto `barbearia_app`, execute:
     ```bash
     flutter pub get
     flutter run -d chrome
     ```
   - *(Certifique-se de que a API já esteja em execução antes de realizar login no aplicativo).*

---

## ✅ Conclusão

O desenvolvimento do **BarberApp** permitiu aplicar na prática os conceitos de desenvolvimento mobile multiplataforma, arquitetura MVVM e consumo de APIs RESTful. A integração entre Flutter e Spring Boot entregou um sistema funcional de ponta a ponta, resolvendo o problema de conflito de horários e descontrole financeiro comum em barbearias, mantendo o código organizado e preparado para futuras evoluções.
