# 🎯 Frontend - Consumindo Unleash

Guia completo para integrar Unleash e consumir Feature Toggles e Canary Deployments no Frontend.

## 📋 Índice

1. [Instalação](#instalação)
2. [Configuração Básica](#configuração-básica)
3. [React Hooks](#react-hooks)
4. [Vue Composables](#vue-composables)
5. [Angular Services](#angular-services)
6. [JavaScript Puro](#javascript-puro)
7. [Contexto Dinâmico](#contexto-dinâmico)
8. [Cache e Performance](#cache-e-performance)
9. [Métricas e Logging](#métricas-e-logging)
10. [Troubleshooting](#troubleshooting)

---

## 🚀 Instalação

### React

```bash
npm install @unleash/proxy-client @unleash/proxy-client-react
```

### Vue

```bash
npm install @unleash/proxy-client @unleash/proxy-client-vue
```

### Angular

```bash
npm install @unleash/proxy-client
```

### Vanilla JavaScript

```bash
npm install @unleash/proxy-client
```

---

## ⚙️ Configuração Básica

### Variáveis de Ambiente

Criar arquivo `.env.local`:

```bash
REACT_APP_UNLEASH_URL=http://localhost:3001
REACT_APP_UNLEASH_CLIENT_KEY=default:development.unleash-insecure-frontend-api
REACT_APP_UNLEASH_APP_NAME=call-center-web
```

Para produção, usar tokens seguros:

```bash
REACT_APP_UNLEASH_URL=https://unleash.empresa.com
REACT_APP_UNLEASH_CLIENT_KEY=<token-seguro>
REACT_APP_UNLEASH_APP_NAME=call-center-web
```

---

## ⚛️ React Hooks

### Setup Inicial

```javascript
// src/lib/unleash.js
import { createClient } from '@unleash/proxy-client';

export const unleashClient = createClient({
  url: process.env.REACT_APP_UNLEASH_URL,
  clientKey: process.env.REACT_APP_UNLEASH_CLIENT_KEY,
  appName: process.env.REACT_APP_UNLEASH_APP_NAME,
  pollingInterval: 15000, // Atualizar a cada 15s
  disableMetrics: false,  // Enviar métricas
});
```

### App.jsx - Provider

```javascript
import { FlagProvider } from '@unleash/proxy-client-react';
import { unleashClient } from './lib/unleash';

function App() {
  return (
    <FlagProvider unleashClient={unleashClient} startClient={true}>
      <YourApp />
    </FlagProvider>
  );
}
```

### Uso em Componentes

```javascript
import { useFeature, useFeatureIsOn } from '@unleash/proxy-client-react';

export function Dashboard() {
  // Hook 1: Simples verificação
  const isNovaUIEnabled = useFeatureIsOn('nova-ui');
  
  // Hook 2: Com mais detalhes
  const { isEnabled, loading, error } = useFeature('sistema-agendamento');
  
  if (loading) return <div>Carregando...</div>;
  if (error) return <div>Erro ao carregar features</div>;

  return (
    <div>
      {isNovaUIEnabled && <NovaUI />}
      {isEnabled && <SistemaAgendamento />}
    </div>
  );
}
```

### Context Dinâmico - React

```javascript
import { useContext } from 'react';
import { useFeatureIsOn } from '@unleash/proxy-client-react';

export function AgendaComponent() {
  const { usuario } = useContext(UserContext);
  
  const isEnabled = useFeatureIsOn('sistema-agendamento', {
    userId: usuario.id,
    properties: {
      ambiente: 'prod',
      departamento: usuario.departamento,
      'tipo-usuario': usuario.tipo,
      regiao: usuario.regiao,
    },
  });

  return isEnabled ? <NovoAgendamento /> : <AgendamentoAntigo />;
}
```

### Variantes - A/B Testing - React

```javascript
import { useVariant } from '@unleash/proxy-client-react';

export function CheckoutFlow() {
  const variant = useVariant('checkout-ui', {
    userId: usuario.id,
  });

  switch (variant.name) {
    case 'control':      // Versão original
      return <CheckoutV1 />;
    case 'treatment-a':  // Variante A
      return <CheckoutV2Color={variant.payload?.color} />;
    case 'treatment-b':  // Variante B
      return <CheckoutV3 />;
    default:             // Flag desativada
      return <CheckoutV1 />;
  }
}
```

---

## 🟢 Vue Composables

### Setup Inicial - main.js

```javascript
import { createClient } from '@unleash/proxy-client';
import { FlagProvider } from '@unleash/proxy-client-vue';

const unleashClient = createClient({
  url: import.meta.env.VITE_UNLEASH_URL,
  clientKey: import.meta.env.VITE_UNLEASH_CLIENT_KEY,
  appName: import.meta.env.VITE_UNLEASH_APP_NAME,
  pollingInterval: 15000,
});

app.use(FlagProvider, { unleashClient, startClient: true });
```

### Uso em Componentes Vue

```vue
<template>
  <div>
    <!-- simples verificação -->
    <NovaUI v-if="isOn('nova-ui')" />
    
    <!-- com estado -->
    <div v-if="loading">Carregando...</div>
    <SistemaAgendamento v-else-if="isEnabled" />
  </div>
</template>

<script setup>
import { useFeature, useFeatureIsOn } from '@unleash/proxy-client-vue';
import { inject, computed } from 'vue';

const usuario = inject('usuario');

// Simples
const isOn = useFeatureIsOn();

// Com estado e contexto
const { isEnabled, loading } = useFeature('sistema-agendamento', {
  userId: usuario.value.id,
  properties: {
    ambiente: 'prod',
    departamento: usuario.value.departamento,
  },
});
</script>
```

---

## 🔧 Angular Services

### UnleashService

```typescript
import { Injectable } from '@angular/core';
import { createClient, IClient } from '@unleash/proxy-client';
import { BehaviorSubject } from 'rxjs';

@Injectable({
  providedIn: 'root',
})
export class UnleashService {
  private client: IClient;
  private loading$ = new BehaviorSubject(true);

  constructor() {
    this.client = createClient({
      url: environment.unleashUrl,
      clientKey: environment.unleashClientKey,
      appName: environment.unleashAppName,
      pollingInterval: 15000,
    });

    this.client.start();
    this.loading$.next(false);
  }

  isEnabled(featureName: string, context?: any): boolean {
    return this.client.isEnabled(featureName, context);
  }

  getVariant(featureName: string, context?: any): any {
    return this.client.getVariant(featureName, context);
  }

  getLoading() {
    return this.loading$.asObservable();
  }
}
```

### Uso em Componentes

```typescript
import { Component } from '@angular/core';
import { UnleashService } from './services/unleash.service';

@Component({
  selector: 'app-dashboard',
  template: `
    <div>
      <app-nova-ui *ngIf="isNovaUIEnabled"></app-nova-ui>
      <app-sistema-agendamento *ngIf="isAgendamentoEnabled"></app-sistema-agendamento>
    </div>
  `,
})
export class DashboardComponent {
  isNovaUIEnabled: boolean;
  isAgendamentoEnabled: boolean;

  constructor(private unleash: UnleashService, private user: UserService) {
    this.user.usuario$.subscribe(user => {
      this.isNovaUIEnabled = this.unleash.isEnabled('nova-ui');
      this.isAgendamentoEnabled = this.unleash.isEnabled('sistema-agendamento', {
        userId: user.id,
        properties: {
          ambiente: 'prod',
          tipo: user.tipo,
        },
      });
    });
  }
}
```

---

## 📝 JavaScript Puro

### Uso Básico

```javascript
import { createClient } from '@unleash/proxy-client';

const unleash = createClient({
  url: 'http://localhost:3001',
  clientKey: 'default:development.unleash-insecure-frontend-api',
  appName: 'call-center-web',
});

// Iniciar cliente
await unleash.start();

// Verificar feature
if (unleash.isEnabled('nova-ui')) {
  console.log('Nova UI está ativada!');
}

// Com contexto
const novaUI = unleash.isEnabled('nova-ui', {
  userId: 'user-123',
  properties: {
    ambiente: 'prod',
  },
});

// Com variantes
const variant = unleash.getVariant('checkout-ui', {
  userId: 'user-123',
});

if (variant.enabled && variant.name === 'treatment-a') {
  console.log('Usar tratamento A');
}
```

### Eventos

```javascript
unleash.on('ready', () => {
  console.log('Unleash pronto!');
});

unleash.on('update', () => {
  console.log('Features atualizadas');
});

unleash.on('error', (error) => {
  console.error('Erro no Unleash:', error);
});

// Ao desligar
unleash.destroy();
```

---

## 🎯 Contexto Dinâmico

### Estrutura Recomendada

```javascript
const context = {
  // Obrigatório
  userId: usuario.id,
  
  // Recomendado
  sessionId: sessionStorage.getItem('sessionId'),
  
  // Propriedades customizadas
  properties: {
    ambiente: process.env.NODE_ENV,
    departamento: usuario.departamento,
    'tipo-usuario': usuario.rolle,  // agente, supervisor, admin
    regiao: usuario.regiao,
    versaoApp: '1.2.3',
    plano: usuario.plano,  // free, pro, enterprise
  },
};
```

### Exemplo Real

```javascript
// services/unleashContext.js
export function getUnleashContext(usuario, session) {
  return {
    userId: usuario.id,
    sessionId: session.id,
    properties: {
      ambiente: getAmbiente(),
      departamento: usuario.departamento_id,
      'tipo-usuario': usuario.role,
      regiao: usuario.regiao,
      versaoApp: APP_VERSION,
      plano: usuario.plano,
      admin: usuario.is_admin,
      ativo: usuario.ativo,
    },
  };
}

// No seu componente
import { getUnleashContext } from '@/services/unleashContext';

export function MeuComponente() {
  const { usuario } = useAuth();
  const { session } = useSession();
  
  const context = getUnleashContext(usuario, session);
  const isEnabled = unleash.isEnabled('nova-ui', context);
  
  return isEnabled ? <NovaUI /> : <UIAntiga />;
}
```

---

## ⚡ Cache e Performance

### Validação Local

```javascript
// Não fazer chamadas desnecessárias
const IsEnabledWrapper = ({ featureName, children }) => {
  const isEnabled = useFeatureIsOn(featureName);
  return isEnabled ? children : null;
};

// Usar CSS ao invés de renderização condicional para grandes blocos
const styles = `
  .feature-flag { display: none; }
  .feature-flag.enabled { display: block; }
`;

if (unleash.isEnabled('nova-ui')) {
  document.querySelector('.feature-flag').classList.add('enabled');
}
```

### Lazy Loading

```javascript
// Não carregue código não usado
const NovaUI = lazy(() => import('./components/NovaUI'));

export function Dashboard() {
  const isEnabled = useFeatureIsOn('nova-ui');
  
  return (
    <>
      {isEnabled && (
        <Suspense fallback={<Spinner />}>
          <NovaUI />
        </Suspense>
      )}
    </>
  );
}
```

### Mecanismo de Fallback

```javascript
function isEnabledWithFallback(featureName, fallbackValue = false) {
  try {
    return unleash.isEnabled(featureName);
  } catch (error) {
    console.error(`Erro ao verificar ${featureName}:`, error);
    return fallbackValue;  // Usar valor padrão em caso de erro
  }
}
```

---

## 📊 Métricas e Logging

### Capturar Impressões

```javascript
// Automaticamente habilitado (impressionData: true no Unleash)
const isEnabled = unleash.isEnabled('nova-ui', {
  userId: 'user-123',
});
// Isso registra: usuário viu o feature nova-ui = true/false

// Ver métricas após tempo
setTimeout(() => {
  // O Unleash envia métricas a cada 15s (pollingInterval)
  console.log('Métricas enviadas para Unleash');
}, 15000);
```

### Logging Customizado

```javascript
class UnleashLogger {
  constructor() {
    this.events = [];
  }

  logFeatureCheck(featureName, enabled, context) {
    this.events.push({
      timestamp: new Date().toISOString(),
      feature: featureName,
      enabled,
      userId: context?.userId,
      ambiente: context?.properties?.ambiente,
    });
  }

  getMetrics() {
    return this.events;
  }

  sendToBackend() {
    fetch('/api/metrics/unleash', {
      method: 'POST',
      body: JSON.stringify(this.events),
    });
  }
}

const logger = new UnleashLogger();

// Usar:
if (unleash.isEnabled('nova-ui', context)) {
  logger.logFeatureCheck('nova-ui', true, context);
}
```

---

## 🐛 Troubleshooting

### Feature não ativa mesmo com canary 100%

```javascript
// 1. Verificar se está recebendo contexto correto
console.log('Contexto:', context);

// 2. Verificar se feature existe
const features = await fetch('http://localhost:3001/api/client/features')
  .then(r => r.json());
console.log('Features disponíveis:', features);

// 3. Verificar token
// Token esperado: "*:development.unleash-insecure-frontend-api"
```

### "Cannot read property 'isEnabled' of undefined"

```javascript
// Aguardar que Unleash esteja pronto antes de usar
await unleashClient.start();

// Ou usar listener
unleashClient.on('ready', () => {
  const isEnabled = unleashClient.isEnabled('nova-ui');
});
```

### Canary não funciona corretamente

1. Verificar se `stickiness` está configurado (userId recomendado)
2. Verificar se `userId` no contexto é consistente
3. Verificar algoritmo de hash no Unleash:

```javascript
// UserID "user-123" deve sempre resultar no mesmo valor em 10% canary
// Se mudar userId entre sessão, resultado muda!

// ✅ Correto
const context = { userId: usuario.id }; // Consistente

// ❌ Errado
const context = { userId: Math.random() }; // Cada vez diferente!
```

---

## 📚 Documentação Oficial

- SDK JavaScript: https://github.com/Unleash/proxy-client-js
- SDK React: https://github.com/Unleash/proxy-client-react
- SDK Vue: https://github.com/Unleash/proxy-client-vue
- Docs Oficial: https://docs.getunleash.io
