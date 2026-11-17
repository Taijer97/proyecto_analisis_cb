import { StrictMode, useState } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import LoginScreen from './features/auth/LoginScreen.tsx'
import { getToken, getUser, installAuthFetch } from './services/auth'

installAuthFetch()

function AuthGate() {
  const [loggedIn, setLoggedIn] = useState(() => Boolean(getToken() && getUser()))
  return loggedIn ? <App /> : <LoginScreen onLogin={() => setLoggedIn(true)} />
}

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <AuthGate />
  </StrictMode>,
)
