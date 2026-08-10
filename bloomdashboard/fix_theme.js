const fs = require('fs');
const file = 'src/app/globals.css';
let content = fs.readFileSync(file, 'utf8');

const lightVars = `:root {
  /* Premium Light Layered Palette */
  --bg-page: #F3F5F7;
  --bg-surface: #FFFFFF;
  --bg-card: #FFFFFF;
  
  /* Borders and Glass */
  --border-light: rgba(0, 0, 0, 0.06);
  --border-strong: rgba(0, 0, 0, 0.12);
  --glass-bg: rgba(255, 255, 255, 0.7);
  --glass-hover: rgba(255, 255, 255, 0.9);
  
  /* Gradients */
  --grad-primary: linear-gradient(135deg, #FF7B8B 0%, #FFA66E 100%);
  --grad-hover: linear-gradient(135deg, #FF8C99 0%, #FFB280 100%);
  
  /* Text */
  --text-primary: #111827; /* Deep charcoal */
  --text-secondary: #4B5563; /* Slate */
  --text-muted: #9CA3AF; /* Light gray */`;

content = content.replace(/:root \{[\s\S]*?--text-muted: [^;]+;/m, lightVars);

const lightShadows = `  /* Shadows */
  --shadow-sm: 0 2px 8px rgba(0,0,0,0.04);
  --shadow-md: 0 8px 24px rgba(0,0,0,0.08);
  --shadow-glow: 0 8px 32px rgba(255, 123, 139, 0.15);
}`;

content = content.replace(/\/\* Shadows \*\/[\s\S]*?\}/m, lightShadows);

fs.writeFileSync(file, content);
console.log('Fixed theme vars');
