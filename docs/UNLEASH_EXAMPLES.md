# 🛠️ Exemplos - Unleash

Exemplos prontos para usar em diferentes contextos.

## 📁 Índice

1. [React Completo](#react-completo)
2. [Node.js/Express](#nodejs-express)
3. [Vue 3](#vue-3)
4. [Angular](#angular)
5. [Svelte](#svelte)
6. [Next.js](#nextjs)

---

## ⚛️ React Completo

### src/lib/unleash.js

```javascript
import { createClient } from '@unleash/proxy-client';

const client = createClient({
  url: process.env.REACT_APP_UNLEASH_URL || 'http://localhost:3001',
  clientKey: process.env.REACT_APP_UNLEASH_CLIENT_KEY || 
    'default:development.unleash-insecure-frontend-api',
  appName: process.env.REACT_APP_UNLEASH_APP || 'call-center-web',
  pollingInterval: 15000,
});

export default client;
```

### src/App.jsx

```javascript
import { FlagProvider } from '@unleash/proxy-client-react';
import unleashClient from './lib/unleash';
import Dashboard from './pages/Dashboard';

function App() {
  return (
    <FlagProvider unleashClient={unleashClient} startClient={true}>
      <Dashboard />
    </FlagProvider>
  );
}

export default App;
```

### src/pages/Dashboard.jsx

```javascript
import { useFeatureIsOn, useVariant } from '@unleash/proxy-client-react';
import { useContext } from 'react';
import { UserContext } from '../context/UserContext';

export default function Dashboard() {
  const { user } = useContext(UserContext);
  
  const novaUIEnabled = useFeatureIsOn('nova-ui');
  const agendamentoEnabled = useFeatureIsOn('sistema-agendamento', {
    userId: user?.id,
    properties: {
      departamento: user?.departamento,
      tipo: user?.tipo,
    },
  });
  
  const checkoutVariant = useVariant('checkout-ui', {
    userId: user?.id,
  });

  return (
    <div className="dashboard">
      <h1>Call Center Dashboard</h1>
      
      {/* Feature Toggle Simples */}
      {novaUIEnabled && (
        <section className="nova-ui">
          <h2>✨ Nova Interface</h2>
          <p>Você está vendo a nova interface!</p>
        </section>
      )}
      
      {/* Feature com Contexto */}
      {agendamentoEnabled ? (
        <section className="agendamento">
          <h2>📅 Novo Agendamento</h2>
          <AgendamentoNovo />
        </section>
      ) : (
        <section className="agendamento">
          <h2>📅 Agendamento</h2>
          <AgendamentoAntigo />
        </section>
      )}
      
      {/* Variante - A/B Testing */}
      <section className="checkout">
        <Checkout variant={checkoutVariant} />
      </section>
    </div>
  );
}

function Checkout({ variant }) {
  if (!variant.enabled) {
    return <CheckoutV1 />;
  }

  const { name, payload } = variant;
  
  if (name === 'treatment-a') {
    return <CheckoutV2 color={payload?.color} />;
  }
  
  if (name === 'treatment-b') {
    return <CheckoutV3 />;
  }
  
  return <CheckoutV1 />;
}

// Componentes dummy
function AgendamentoNovo() {
  return <div>Sistema novo com calendário integrado 📅</div>;
}

function AgendamentoAntigo() {
  return <div>Sistema antigo de agendamento</div>;
}

function CheckoutV1() {
  return <div>Checkout V1 (Original)</div>;
}

function CheckoutV2({ color }) {
  return <div style={{ background: color }}>Checkout V2 (Variante A)</div>;
}

function CheckoutV3() {
  return <div>Checkout V3 (Variante B)</div>;
}
```

### src/hooks/useFeatures.js

```javascript
import { useContext, useEffect, useState } from 'react';
import { useFeatureIsOn, useVariant } from '@unleash/proxy-client-react';
import { UserContext } from '../context/UserContext';

export function useFeatureContext(featureName) {
  const { user } = useContext(UserContext);
  
  return useFeatureIsOn(featureName, {
    userId: user?.id,
    sessionId: sessionStorage.getItem('sessionId'),
    properties: {
      ambiente: process.env.NODE_ENV,
      departamento: user?.departamento,
      'tipo-usuario': user?.role,
      regiao: user?.regiao,
      admin: user?.is_admin,
    },
  });
}

// Uso: const isEnabled = useFeatureContext('nova-ui');
```

---

## 🟢 Node.js + Express

### Installation

```bash
npm install unleash-client express
```

### server.js

```javascript
const express = require('express');
const { initialize } = require('unleash-client');

const app = express();

// Inicializar Unleash
const unleash = initialize({
  url: process.env.UNLEASH_URL || 'http://localhost:3001/api',
  appName: process.env.APP_NAME || 'call-center-api',
  customHttpOptions: {
    headers: {
      'Authorization': '*:development.unleash-insecure-frontend-api',
    },
  },
  pollingInterval: 15000,
});

unleash.on('ready', () => {
  console.log('✅ Unleash initialized');
});

unleash.on('error', (error) => {
  console.error('❌ Unleash error:', error);
});

// Middleware para por contexto na request
app.use((req, res, next) => {
  req.unleashContext = {
    userId: req.user?.id,
    sessionId: req.sessionID,
    properties: {
      ambiente: process.env.NODE_ENV,
      tipo: req.user?.role,
      ativo: req.user?.ativo,
    },
  };
  next();
});

// Rota de exemplo
app.get('/api/features', (req, res) => {
  const features = {
    'nova-ui': unleash.isEnabled('nova-ui', req.unleashContext),
    'sistema-agendamento': unleash.isEnabled('sistema-agendamento', req.unleashContext),
    'modo-manutencao': unleash.isEnabled('modo-manutencao'),
  };
  
  res.json(features);
});

// Rota de agendamento con feature toggle
app.post('/api/agendamentos', (req, res) => {
  if (!unleash.isEnabled('sistema-agendamento', req.unleashContext)) {
    return res.status(503).json({
      error: 'Feature não disponível para seu perfil',
    });
  }
  
  // Lógica do novo agendamento
  res.json({ message: 'Agendamento criado com novo sistema' });
});

// Health check
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    unleash: unleash.count > 0,
  });
});

app.listen(3000, () => {
  console.log('🚀 Server started on port 3000');
});
```

### middlewares/unleash.js

```javascript
const { initialize } = require('unleash-client');

let unleashInstance;

async function initializeUnleash() {
  unleashInstance = initialize({
    url: process.env.UNLEASH_URL,
    appName: process.env.APP_NAME,
    customHttpOptions: {
      headers: {
        'Authorization': process.env.UNLEASH_TOKEN,
      },
    },
  });

  return new Promise((resolve) => {
    unleashInstance.on('ready', resolve);
  });
}

function unleashMiddleware(req, res, next) {
  req.features = {
    isEnabled: (name, context = {}) => {
      return unleashInstance.isEnabled(name, {
        userId: req.user?.id,
        ...context,
      });
    },
    getVariant: (name, context = {}) => {
      return unleashInstance.getVariant(name, {
        userId: req.user?.id,
        ...context,
      });
    },
  };
  next();
}

module.exports = {
  initializeUnleash,
  unleashMiddleware,
};
```

### services/agendamentoService.js

```javascript
class AgendamentoService {
  constructor(unleash) {
    this.unleash = unleash;
  }

  criarAgendamento(dados, context) {
    const isEnabled = this.unleash.isEnabled('sistema-agendamento', context);
    
    if (isEnabled) {
      return this.criarAgendamentoNovo(dados);
    } else {
      return this.criarAgendamentoAntigo(dados);
    }
  }

  criarAgendamentoNovo(dados) {
    // Novo sistema com integração de calendário
    return {
      sistema: 'novo',
      status: 'agendado',
      notificacoes: true,
      // ... lógica nova
    };
  }

  criarAgendamentoAntigo(dados) {
    // Sistema antigo
    return {
      sistema: 'antigo',
      status: 'agendado',
      // ... lógica antiga
    };
  }
}

module.exports = AgendamentoService;
```

---

## 🟢 Vue 3

### src/main.js

```javascript
import { createApp } from 'vue'
import { createClient } from '@unleash/proxy-client'
import { FlagProvider } from '@unleash/proxy-client-vue'
import App from './App.vue'

const unleashClient = createClient({
  url: import.meta.env.VITE_UNLEASH_URL,
  clientKey: import.meta.env.VITE_UNLEASH_CLIENT_KEY,
  appName: 'call-center-vue',
})

const app = createApp(App)
app.use(FlagProvider, { unleashClient, startClient: true })
app.mount('#app')
```

### src/App.vue

```vue
<template>
  <div class="app">
    <Header />
    <Dashboard />
  </div>
</template>

<script setup>
import Header from '@/components/Header.vue'
import Dashboard from '@/pages/Dashboard.vue'
</script>
```

### src/pages/Dashboard.vue

```vue
<template>
  <main class="dashboard">
    <!-- Feature Toggle Simples -->
    <section v-if="isOn('nova-ui')" class="nova-ui">
      <h2>✨ Nova Interface</h2>
      <NovaUI />
    </section>

    <!-- Feature com Estado -->
    <section class="agendamento">
      <div v-if="agendamentoLoading">Carregando...</div>
      <NovoAgendamento v-else-if="agendamentoEnabled" />
      <AgendamentoAntigo v-else />
    </section>

    <!-- Variante -->
    <section class="checkout">
      <component :is="checkoutComponent" :payload="checkoutVariant.payload" />
    </section>
  </main>
</template>

<script setup>
import { inject, computed } from 'vue'
import { useFeature, useFeatureIsOn } from '@unleash/proxy-client-vue'
import { useUserStore } from '@/stores/user'
import NovaUI from '@/components/NovaUI.vue'
import NovoAgendamento from '@/components/Agendamento/Novo.vue'
import AgendamentoAntigo from '@/components/Agendamento/Antigo.vue'
import CheckoutV1 from '@/components/Checkout/V1.vue'
import CheckoutV2 from '@/components/Checkout/V2.vue'
import CheckoutV3 from '@/components/Checkout/V3.vue'

const user = useUserStore()
const isOn = useFeatureIsOn()

// Simples
const { isEnabled: novaUIEnabled } = useFeature('nova-ui')

// Com contexto
const { isEnabled: agendamentoEnabled, loading: agendamentoLoading } = useFeature(
  'sistema-agendamento',
  {
    userId: user.id,
    properties: {
      departamento: user.departamento,
      tipo: user.tipo,
    },
  }
)

// Variante
const checkoutVariant = useVariant('checkout-ui', {
  userId: user.id,
})

const checkoutComponent = computed(() => {
  if (!checkoutVariant.value.enabled) return CheckoutV1
  if (checkoutVariant.value.name === 'treatment-a') return CheckoutV2
  if (checkoutVariant.value.name === 'treatment-b') return CheckoutV3
  return CheckoutV1
})
</script>

<style scoped>
.dashboard {
  display: grid;
  grid-template-columns: 1fr;
  gap: 2rem;
  padding: 2rem;
}

section {
  padding: 1rem;
  border: 1px solid #e0e0e0;
  border-radius: 8px;
}
</style>
```

---

## 🔧 Angular

### src/app/services/unleash.service.ts

```typescript
import { Injectable } from '@angular/core'
import { createClient, IClient } from '@unleash/proxy-client'
import { BehaviorSubject, Observable } from 'rxjs'

@Injectable({
  providedIn: 'root',
})
export class UnleashService {
  private client: IClient
  private loading$ = new BehaviorSubject(false)
  private features$ = new BehaviorSubject<Map<string, boolean>>(new Map())

  constructor() {
    this.client = createClient({
      url: 'http://localhost:3001',
      clientKey: 'default:development.unleash-insecure-frontend-api',
      appName: 'call-center-angular',
      pollingInterval: 15000,
    })

    this.client.on('ready', () => {
      this.loading$.next(false)
      this.updateFeatures();
    })

    this.client.on('update', () => {
      this.updateFeatures()
    })

    this.client.start()
  }

  private updateFeatures(): void {
    const features = new Map([
      ['nova-ui', this.isEnabled('nova-ui')],
      ['sistema-agendamento', this.isEnabled('sistema-agendamento')],
      ['modo-manutencao', this.isEnabled('modo-manutencao')],
    ])
    this.features$.next(features)
  }

  isEnabled(featureName: string, context?: any): boolean {
    return this.client.isEnabled(featureName, context)
  }

  getVariant(featureName: string, context?: any): any {
    return this.client.getVariant(featureName, context)
  }

  getFeatures(): Observable<Map<string, boolean>> {
    return this.features$.asObservable()
  }

  getLoading(): Observable<boolean> {
    return this.loading$.asObservable()
  }
}
```

### src/app/pages/dashboard/dashboard.component.ts

```typescript
import { Component, OnInit } from '@angular/core'
import { CommonModule } from '@angular/common'
import { UnleashService } from '@/services/unleash.service'
import { UserService } from '@/services/user.service'

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [CommonModule],
  template: `
    <div class="dashboard">
      <h1>Call Center Dashboard</h1>
      
      <section *ngIf="isNovaUIEnabled" class="nova-ui">
        <h2>✨ Nova Interface</h2>
        <app-nova-ui></app-nova-ui>
      </section>

      <section class="agendamento">
        <ng-container *ngIf="isAgendamentoEnabled">
          <app-agendamento-novo></app-agendamento-novo>
        </ng-container>
        <ng-container *ngIf="!isAgendamentoEnabled">
          <app-agendamento-antigo></app-agendamento-antigo>
        </ng-container>
      </section>
    </div>
  `,
})
export class DashboardComponent implements OnInit {
  isNovaUIEnabled = false
  isAgendamentoEnabled = false

  constructor(
    private unleash: UnleashService,
    private user: UserService
  ) {}

  ngOnInit(): void {
    this.user.usuario$.subscribe((usuario) => {
      this.updateFeatures(usuario);
    })
  }

  private updateFeatures(usuario: any): void {
    this.isNovaUIEnabled = this.unleash.isEnabled('nova-ui')
    this.isAgendamentoEnabled = this.unleash.isEnabled(
      'sistema-agendamento',
      {
        userId: usuario.id,
        properties: {
          departamento: usuario.departamento,
          tipo: usuario.tipo,
        },
      }
    )
  }
}
```

---

## 💨 Svelte

### src/lib/unleash.js

```javascript
import { writable } from 'svelte/store'
import { createClient } from '@unleash/proxy-client'

export const unleashClient = createClient({
  url: 'http://localhost:3001',
  clientKey: 'default:development.unleash-insecure-frontend-api',
  appName: 'call-center-svelte',
})

export const features = writable({})
export const loading = writable(true)

unleashClient.on('ready', () => {
  loading.set(false)
  updateFeatures()
})

unleashClient.on('update', updateFeatures)

function updateFeatures() {
  features.set({
    'nova-ui': unleashClient.isEnabled('nova-ui'),
    'sistema-agendamento': unleashClient.isEnabled('sistema-agendamento'),
  })
}

unleashClient.start()
```

### src/routes/+page.svelte

```svelte
<script>
  import { features } from '$lib/unleash'
  import NovaUI from '$lib/components/NovaUI.svelte'
  import Agendamento from '$lib/components/Agendamento.svelte'
</script>

<main>
  <h1>Call Center</h1>
  
  {#if $features['nova-ui']}
    <section>
      <NovaUI />
    </section>
  {/if}

  <section>
    {#if $features['sistema-agendamento']}
      <Agendamento />
    {:else}
      <p>Agendamento indisponível</p>
    {/if}
  </section>
</main>

<style>
  main {
    padding: 2rem;
  }
</style>
```

---

## 🚀 Next.js

### lib/unleash.ts

```typescript
import { createClient } from '@unleash/proxy-client'

export const unleashClient = createClient({
  url: process.env.NEXT_PUBLIC_UNLEASH_URL!,
  clientKey: process.env.NEXT_PUBLIC_UNLEASH_CLIENT_KEY!,
  appName: 'call-center-nextjs',
})
```

### app/layout.tsx

```typescript
'use client'

import { useEffect } from 'react'
import { FlagProvider } from '@unleash/proxy-client-react'
import { unleashClient } from '@/lib/unleash'

export default function RootLayout({ children }) {
  useEffect(() => {
    unleashClient.start()
  }, [])

  return (
    <html>
      <body>
        <FlagProvider unleashClient={unleashClient}>
          {children}
        </FlagProvider>
      </body>
    </html>
  )
}
```

### app/dashboard/page.tsx

```typescript
'use client'

import { useFeatureIsOn } from '@unleash/proxy-client-react'

export default function Dashboard() {
  const isNovaUIEnabled = useFeatureIsOn('nova-ui')

  return (
    <main>
      <h1>Dashboard</h1>
      {isNovaUIEnabled && <NovaUI />}
    </main>
  )
}
```

---

**Veja [UNLEASH_FRONTEND.md](UNLEASH_FRONTEND.md) para documentação completa!**
