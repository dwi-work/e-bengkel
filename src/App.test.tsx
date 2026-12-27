import '@testing-library/jest-dom/vitest'
import { render, screen } from '@testing-library/react'
import { describe, expect, it } from 'vitest'
import App from './App'

describe('App', () => {
  it('menampilkan fondasi aplikasi', () => {
    render(<App />)

    expect(
      screen.getByRole('heading', { name: 'Aplikasi siap dikembangkan' }),
    ).toBeInTheDocument()
  })
})
