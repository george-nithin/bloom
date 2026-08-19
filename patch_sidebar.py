file_path = "bloomdashboard/src/app/page.js"

with open(file_path, "r") as f:
    content = f.read()

# Make sure we have Link imported
if "import Link from 'next/link';" not in content:
    content = content.replace("import React, { useState, useEffect, useRef } from 'react';", "import React, { useState, useEffect, useRef } from 'react';\nimport Link from 'next/link';")

# Add the link to the sidebar
new_nav_item = """            <Link href="/stories" style={{ textDecoration: 'none', color: 'inherit' }}>
              <div className="nav-item">
                <Icon.Overview /> Daily Stories
              </div>
            </Link>
            <div className={`nav-item ${activeTab === 'analytics'"""

content = content.replace("            <div className={`nav-item ${activeTab === 'analytics'", new_nav_item)

with open(file_path, "w") as f:
    f.write(content)
