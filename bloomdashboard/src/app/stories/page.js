"use client";
import React, { useState, useEffect } from 'react';
import Link from 'next/link';
import { supabase } from '../../lib/supabase';
import { adminFetchJson } from '../../lib/adminClient';

export default function StoriesPage() {
  const [stories, setStories] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchStories();
  }, []);

  const fetchStories = async () => {
    const { data, error } = await supabase
      .from('daily_stories')
      .select('*')
      .order('created_at', { ascending: false });
    
    if (error) console.error("Error fetching stories", error);
    else setStories(data);
    setLoading(false);
  };

  const deleteStory = async (id) => {
    if (confirm("Are you sure you want to delete this story?")) {
      await adminFetchJson('/api/admin/catalog', {
        method: 'POST',
        body: { table: 'daily_stories', operation: 'delete', id },
      });
      fetchStories();
    }
  };

  if (loading) return <div>Loading...</div>;

  return (
    <div style={{ padding: 20 }}>
      <h1>Daily Stories</h1>
      <Link href="/stories/new">
        <button style={{ marginBottom: 20, padding: '10px 20px', background: '#007bff', color: '#fff', border: 'none', borderRadius: 5, cursor: 'pointer' }}>Create New Story</button>
      </Link>
      
      <table style={{ width: '100%', borderCollapse: 'collapse' }}>
        <thead>
          <tr>
            <th style={{ borderBottom: '1px solid #ccc', padding: 10, textAlign: 'left' }}>Title</th>
            <th style={{ borderBottom: '1px solid #ccc', padding: 10, textAlign: 'left' }}>Category</th>
            <th style={{ borderBottom: '1px solid #ccc', padding: 10, textAlign: 'left' }}>Phases</th>
            <th style={{ borderBottom: '1px solid #ccc', padding: 10, textAlign: 'left' }}>Actions</th>
          </tr>
        </thead>
        <tbody>
          {stories.map(s => (
            <tr key={s.id}>
              <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{s.title}</td>
              <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{s.category}</td>
              <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{s.phases?.join(', ')}</td>
              <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>
                <button onClick={() => deleteStory(s.id)} style={{ padding: '5px 10px', background: 'red', color: 'white', border: 'none', borderRadius: 3, cursor: 'pointer' }}>Delete</button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
