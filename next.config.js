/** @type {import('next').NextConfig} */
const nextConfig = {
  // Netlify SSR을 위해 output: 'export' 제거
  trailingSlash: true,
  images: {
    unoptimized: true
  }
}

module.exports = nextConfig 