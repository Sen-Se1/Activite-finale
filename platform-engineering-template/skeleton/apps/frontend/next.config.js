/** @type {import('next').NextConfig} */
const nextConfig = {
  output: 'standalone',
  reactStrictMode: true,
  // Active instrumentation.js pour l'initialisation OpenTelemetry côté serveur (T10.3)
  experimental: {
    instrumentationHook: true,
    outputFileTracingIncludes: {
      '/api/backend-health': ['./node_modules/@opentelemetry/**', './node_modules/@grpc/**'],
    },
  },
  // Les SDK OTel utilisent des modules Node (fs, path, zlib) : les charger à l'exécution
  // plutôt que de les empaqueter dans le bundle webpack (incluant le runtime edge).
  webpack: (config, { isServer }) => {
    if (isServer) {
      const externals = Array.isArray(config.externals)
        ? config.externals
        : [config.externals].filter(Boolean);
      externals.push(({ request }, callback) => {
        if (request && request.startsWith('@opentelemetry/')) {
          return callback(null, `commonjs ${request}`);
        }
        return callback();
      });
      config.externals = externals;
    }
    return config;
  },
  env: {
    NEXT_PUBLIC_APP_NAME: process.env.NEXT_PUBLIC_APP_NAME || 'app-frontend',
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'http://localhost:4000',
  },
};

module.exports = nextConfig;
