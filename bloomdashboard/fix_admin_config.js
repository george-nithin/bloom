const fs = require('fs');
const file = 'src/components/adminConfig.js';
let content = fs.readFileSync(file, 'utf8');

// 1. Reorganize Partner Journey
content = content.replace(
  /partner_craving: \{\s*title: 'Partner Craving',\s*tableName: 'partner_craving',\s*group: 'Partner Journey',/g,
  "partner_craving: {\n    title: 'Partner Craving',\n    tableName: 'partner_craving',"
);

content = content.replace(
  /partner_appointment: \{\s*title: 'Partner Appointment',\s*tableName: 'partner_appointment',\s*group: 'Partner Journey',/g,
  "partner_appointment: {\n    title: 'Partner Appointment',\n    tableName: 'partner_appointment',"
);

content = content.replace(
  /partner_data: \{\s*title: 'Partner Data',\s*tableName: 'partner_data',\s*group: 'Partner Journey',/g,
  "partner_data: {\n    title: 'Partner Data',\n    tableName: 'partner_data',"
);

content = content.replace(
  /partner_connection: \{\s*title: 'Partner Connection',\s*tableName: 'partner_connection',\s*group: 'Partner Journey',/g,
  "partner_connection: {\n    title: 'Partner Connections',\n    tableName: 'partner_connection',\n    group: 'Core App',"
);


// 2. Add descriptions to Insight tables
// insight_category
content = content.replace(
  /\{ key: 'section_type', label: 'Section Type', type: 'text' \}/g,
  "{ key: 'section_type', label: 'Section Type', type: 'text', description: 'Defines the UI layout (e.g. grid, list, carousel).' }"
);
content = content.replace(
  /\{ key: 'order_index', label: 'Order Index', type: 'number' \}/g,
  "{ key: 'order_index', label: 'Order Index', type: 'number', description: 'Controls the display order on the Insights screen (lower appears first).' }"
);
content = content.replace(
  /\{ key: 'subtitle', label: 'Subtitle', type: 'text' \}/g,
  "{ key: 'subtitle', label: 'Subtitle', type: 'text', description: 'A short description displayed below the category title.' }"
);

// community_insight
content = content.replace(
  /\{ key: 'gradient', label: 'Gradient', type: 'array' \}/g,
  "{ key: 'gradient', label: 'Gradient', type: 'array', description: 'JSON array of two hex colors for background gradient, e.g., [\"#FF7B8B\", \"#FFA66E\"].' }"
);

// insight_article
content = content.replace(
  /\{ key: 'color', label: 'Color', type: 'text' \}/g,
  "{ key: 'color', label: 'Color', type: 'text', description: 'Hex code for the primary accent color, e.g., #FF7B8B.' }"
);

fs.writeFileSync(file, content);
console.log('Updated adminConfig.js');
