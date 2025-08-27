import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: './apps/desktop/e2e',
  testMatch: /(?:regression|pilot-demo)\.spec\.ts/,
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  reporter: 'html',
  use: {
    baseURL: 'http://localhost:5173',
    trace: 'on-first-retry',
  },
  projects: [
    {
      name: 'chromium',
      use: { ...devices['Desktop Chrome'], viewport: { width: 1440, height: 960 } },
    },
  ],
  webServer: {
    command: 'pnpm --filter @docomply/desktop dev',
    url: 'http://localhost:5173',
    reuseExistingServer: !process.env.CI,
  },
});
