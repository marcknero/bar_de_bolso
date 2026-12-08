Bar de Bolso

Aplicativo mobile em **Flutter** voltado para entusiastas de coquetelaria e mixologia caseira. O app combina um catálogo visual de drinks com o módulo **"O que tem na Geladeira?"**, que filtra a lista de ingredientes por digitação e cruza os itens selecionados para indicar receitas prontas ou quase prontas.

---

## Principais Funcionalidades

* **Catálogo & Destaques (`HomeScreen`):** visualização de coquetéis com filtro por categorias, busca rápida por nome ou ingrediente e acesso direto à receita completa.
* **"O que tem na Geladeira?" (`FridgeScreen`):**
  * Campo de digitação em tempo real para reduzir a lista de ingredientes disponíveis e agilizar a seleção.
  * Seleção/remoção de ingredientes via chips interativos.
  * Algoritmo de cruzamento (*ingredient matching*) separando drinks **prontos para preparar** (0 ingredientes faltando) e **quase prontos** (1 ou 2 ingredientes faltando).
* **Detalhes da Receita (`DrinkDetailScreen`):** imagem do drink, badges de categoria e teor alcoólico, lista de ingredientes com medidas e indicação do que já está na geladeira, além do modo de preparo.
* **Minha Adega / Favoritos (`FavoritesScreen`):** marcação de drinks favoritos com persistência local via `shared_preferences`.
* **Resiliência Offline:** consumo da API pública **TheCocktailDB** com fallback para arquivo JSON local (`assets/data/cocktails_fallback.json`).

---

## Stack Tecnológica

* **Framework:** Flutter (Dart)
* **Gerenciamento de Estado:** `provider` (`ChangeNotifierProvider` / `Consumer`)
* **Consumo de Dados:** `http` (TheCocktailDB API) + asset JSON local
* **Persistência Local:** `shared_preferences`
* **Identidade Visual:** Dark Mode com acentos em ciano, âmbar e rosa neon (`AppTheme`)

---

## Como Executar o Projeto

1. Acesse a pasta do projeto:
   ```bash
   cd bar_de_bolso

```

2. Instale as dependências:
```bash
flutter pub get

```


3. Execute em um emulador ou dispositivo físico:
```bash
flutter run

```



---

## Desenvolvedor

* **Autor:** [Marcos Vinícius S. A. Oliveira]
* **Contexto:** Projeto de disciplina de Desenvolvimento Mobile (Front-end, Navegação e Consumo de Dados)
* **Contato / Repositório:** [GITHUB](http://github.com/marcknero)

## Release

* **Release Page:** [[APK Release](https://github.com/marcknero/bar_de_bolso/releases/tag/v1.0.0)]
* **Download Direto:** [[Download APK](https://github.com/marcknero/bar_de_bolso/releases/download/v1.0.0/bar_de_bolso.apk)]

