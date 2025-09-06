# 📱 EcoTrack - Aplicativo ESG em SwiftUI

> Projeto desenvolvido para a disciplina de **Mobile Development** da FIAP  
> **MVP de aplicativo iOS nativo** focado em **sustentabilidade e ESG**

## 🎯 Sobre o Projeto

O **EcoTrack** é um aplicativo iOS nativo desenvolvido em SwiftUI que contribui para metas de **ESG (Environmental, Social and Governance)**. O app oferece ferramentas para monitoramento da qualidade do ar, simulação de impacto ambiental pessoal e educação sobre práticas sustentáveis.

### 🌟 Principais Funcionalidades

- 📊 **Dashboard Interativo** - Visão geral dos dados ambientais
- 🌬️ **Monitoramento da Qualidade do Ar** - Dados em tempo real por cidade
- 🧮 **Simulador de Pegada de Carbono** - Calcule seu impacto ambiental
- 📚 **Centro Educacional** - Dicas e práticas sustentáveis
- 💬 **Sistema de Feedback** - Compartilhe suas experiências

---

## 🛠️ Tecnologias Utilizadas

- **Swift 5** - Linguagem de programação
- **SwiftUI** - Framework de interface nativa
- **URLSession + async/await** - Consumo de APIs REST
- **Combine** - Programação reativa
- **UserDefaults/CoreData** - Persistência de dados local
- **Swift Charts** - Visualização de dados

---

## 🌐 APIs Integradas

### IBGE Localidades
- **Estados**: `https://servicodados.ibge.gov.br/api/v1/localidades/estados`
- **Municípios**: `https://servicodados.ibge.gov.br/api/v1/localidades/estados/{UF}/municipios`

### OpenAQ (Qualidade do Ar)
- **Dados Atuais**: `https://api.openaq.org/v2/latest?city={CIDADE}&parameter=pm25`

---

## 📱 Estrutura do App

```
EcoTrack-Swift/
├── App/
│   ├── EcoTrack_SwiftApp.swift      # Ponto de entrada do app
│   └── ContentView.swift            # View principal
├── Features/
│   ├── Dashboard/                   # 🏠 Tela inicial
│   ├── AirQuality/                  # 🌬️ Qualidade do ar
│   ├── Simulator/                   # 🧮 Simulador de impacto
│   ├── Education/                   # 📚 Educação ambiental
│   └── Feedback/                    # 💬 Feedback do usuário
├── Services/
│   ├── IBGEService.swift           # Integração com API do IBGE
│   ├── OpenAQService.swift         # Integração com OpenAQ
│   └── SustainabilityService.swift # Serviços de sustentabilidade
├── Models/
│   ├── AirQuality.swift            # Modelo de qualidade do ar
│   ├── EnvironmentalImpact.swift   # Modelo de impacto ambiental
│   ├── Estado.swift                # Modelo de estado (IBGE)
│   ├── Municipio.swift             # Modelo de município (IBGE)
│   ├── SustainabilityTip.swift     # Modelo de dicas
│   └── UserFeedback.swift          # Modelo de feedback
└── Resources/
    ├── Assets.xcassets/            # Recursos visuais
    └── sustainability_tips.json    # Base de dicas sustentáveis
```

---

## 🚀 Como Executar

### Pré-requisitos
- **macOS 13+**
- **Xcode 15+**
- **iOS 16+ Simulator** ou dispositivo físico

### Passos
1. Clone o repositório:
   ```bash
   git clone https://github.com/seu-usuario/EcoTrack-Swift.git
   cd EcoTrack-Swift
   ```

2. Abra o projeto no Xcode:
   ```bash
   open EcoTrack-Swift.xcodeproj
   ```

3. Selecione um simulador ou dispositivo de destino

4. Pressione `Cmd + R` para executar

---

## 🌍 Contribuição ESG

### 🌱 Environmental (Ambiental)
- **Monitoramento da Qualidade do Ar**: Conscientização sobre poluição atmosférica
- **Calculadora de Pegada de Carbono**: Estimativa de impacto ambiental pessoal
- **Educação Ambiental**: Dicas práticas para redução de impacto

### 👥 Social
- **Acessibilidade**: Interface inclusiva seguindo diretrizes de acessibilidade
- **Educação**: Democratização do conhecimento sobre sustentabilidade
- **Engajamento Comunitário**: Sistema de feedback para melhorias contínuas

### 🏛️ Governance (Governança)
- **Transparência**: Código aberto e documentação completa
- **Privacidade**: Dados processados localmente, sem coleta desnecessária
- **Conformidade**: Seguindo boas práticas de desenvolvimento iOS

---

## 📊 Funcionalidades Detalhadas

### 🏠 Dashboard
- Resumo da qualidade do ar da localização atual
- Indicadores visuais de sustentabilidade
- Acesso rápido às principais funcionalidades

### 🌬️ Qualidade do Ar
- Seleção de estado e município (dados IBGE)
- Consulta em tempo real da qualidade do ar
- Interpretação de índices (PM2.5, PM10)
- Alertas sobre condições prejudiciais

### 🧮 Simulador de Impacto
- Cálculo de pegada de carbono baseado em:
  - Quilometragem semanal de veículos
  - Consumo de carne
  - Uso de ar-condicionado
- Sugestões personalizadas de redução

### 📚 Centro Educacional
- Biblioteca de dicas sustentáveis
- Filtros por categoria (água, energia, resíduos)
- Conteúdo curado e baseado em evidências

### 💬 Sistema de Feedback
- Formulário de avaliação da experiência
- Sugestões de melhorias
- Armazenamento local seguro

---

## 📋 Requisitos do Projeto FIAP

- ✅ **Aplicativo nativo iOS em SwiftUI**
- ✅ **Mínimo de 5 telas funcionais**
- ✅ **Consumo de pelo menos um serviço HTTPS**
- ✅ **Foco em ESG e sustentabilidade**
- ✅ **Documentação completa**

---

## 📄 Licença

Este projeto foi desenvolvido para fins educacionais como parte do curso de **Mobile Development** da FIAP.

---

## 👨‍💻 Desenvolvedor

**Arthur Granja**  
Estudante de Mobile Development - FIAP  
📧 [seu-email@fiap.com.br](mailto:seu-email@fiap.com.br)

---

## 🔄 Status do Projeto

🚧 **Em Desenvolvimento** - MVP em construção

### Próximas Funcionalidades
- [ ] Integração com mais APIs ambientais
- [ ] Sistema de notificações push
- [ ] Gamificação e pontuação de sustentabilidade
- [ ] Compartilhamento social de conquistas
- [ ] Modo offline com sincronização

---

*Desenvolvido com 💚 para um futuro mais sustentável*