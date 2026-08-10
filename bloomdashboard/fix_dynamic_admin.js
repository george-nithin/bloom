const fs = require('fs');
const file = 'src/components/DynamicAdminView.js';
let content = fs.readFileSync(file, 'utf8');

content = content.replace(
  /<label className=\"form-label\">\{col\.label\} \{col\.type === 'json' \|\| col\.type === 'array' \? '\(JSON format\)' : ''\}<\/label>/g,
  `<label className="form-label">{col.label} {col.type === 'json' || col.type === 'array' ? '(JSON format)' : ''}</label>
                          {col.description && (
                            <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '8px', marginTop: '-4px', lineHeight: '1.4' }}>
                              {col.description}
                            </div>
                          )}`
);

content = content.replace(
  /<textarea\s*className=\"form-textarea\"\s*value=\{displayVal\}\s*onChange=\{\(e\) => handleChange\(col\.key, e\.target\.value, col\.type\)\}\s*rows=\{4\}\s*\/>/g,
  `<textarea
                              className="form-textarea"
                              value={displayVal}
                              onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                              rows={4}
                              placeholder={col.type === 'array' ? '["item1", "item2"]' : col.type === 'json' ? '{"key": "value"}' : ''}
                            />`
);

content = content.replace(
  /<input\s*className=\"form-input\"\s*type=\{col\.type === 'number' \? 'number' : 'text'\}\s*value=\{displayVal\}\s*onChange=\{\(e\) => handleChange\(col\.key, e\.target\.value, col\.type\)\}\s*\/>/g,
  `<input
                              className="form-input"
                              type={col.type === 'number' ? 'number' : 'text'}
                              value={displayVal}
                              onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                              placeholder={col.type === 'array' ? '["item1", "item2"]' : col.type === 'json' ? '{"key": "value"}' : ''}
                            />`
);

fs.writeFileSync(file, content);
console.log('Fixed DynamicAdminView.js');
