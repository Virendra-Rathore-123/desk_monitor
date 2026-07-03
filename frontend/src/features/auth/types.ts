export interface Admin {
  id: number
  email: string
}

export interface LoginCredentials {
  email: string
  password: string
}

export interface LoginResponse {
  token: string
  admin: Admin
}

export interface MeResponse {
  admin: Admin
}
