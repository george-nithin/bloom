"use client";
import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { supabase } from '../../../lib/supabase';

export default function NewStoryPage() {
  const router = useRouter();
  const [title, setTitle] = useState('');
  const [category, setCategory] = useState('');
  const [place, setPlace] = useState('Main Dashboard');
  const [phases, setPhases] = useState([]);
  
  const [coverImage, setCoverImage] = useState(null);
  const [storyImages, setStoryImages] = useState([]);
  
  const [loading, setLoading] = useState(false);

  const phaseOptions = ["Menstruation", "Follicular", "Ovulation", "Luteal", "Pregnancy"];

  const handlePhaseChange = (phase) => {
    if (phases.includes(phase)) {
      setPhases(phases.filter(p => p !== phase));
    } else {
      setPhases([...phases, phase]);
    }
  };

  const uploadImage = async (file) => {
    const fileExt = file.name.split('.').pop();
    const fileName = `${Math.random()}.${fileExt}`;
    const filePath = `${fileName}`;
    const { error: uploadError } = await supabase.storage.from('stories').upload(filePath, file);
    if (uploadError) {
      throw uploadError;
    }
    const { data } = supabase.storage.from('stories').getPublicUrl(filePath);
    return data.publicUrl;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    
    try {
      let coverImageUrl = null;
      if (coverImage) {
        coverImageUrl = await uploadImage(coverImage);
      }
      
      const uploadedImages = [];
      for (const img of storyImages) {
        const url = await uploadImage(img);
        uploadedImages.push(url);
      }
      
      const { error } = await supabase.from('daily_stories').insert([{
        title,
        category,
        place,
        phases,
        cover_image_url: coverImageUrl,
        images: uploadedImages
      }]);
      
      if (error) throw error;
      
      router.push('/stories');
    } catch (error) {
      console.error("Error creating story", error);
      alert("Error: " + error.message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div style={{ padding: 20, maxWidth: 600 }}>
      <h1>Create New Story</h1>
      <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', gap: 15 }}>
        <div>
          <label style={{ display: 'block', fontWeight: 'bold' }}>Title</label>
          <input required type="text" value={title} onChange={e => setTitle(e.target.value)} style={{ width: '100%', padding: 8 }} />
        </div>
        
        <div>
          <label style={{ display: 'block', fontWeight: 'bold' }}>Category</label>
          <input type="text" value={category} onChange={e => setCategory(e.target.value)} style={{ width: '100%', padding: 8 }} />
        </div>
        
        <div>
          <label style={{ display: 'block', fontWeight: 'bold' }}>Target Phases</label>
          <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
            {phaseOptions.map(phase => (
              <label key={phase} style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
                <input 
                  type="checkbox" 
                  checked={phases.includes(phase)} 
                  onChange={() => handlePhaseChange(phase)} 
                />
                {phase}
              </label>
            ))}
          </div>
        </div>
        
        <div>
          <label style={{ display: 'block', fontWeight: 'bold' }}>Cover Image</label>
          <input type="file" accept="image/*" onChange={e => setCoverImage(e.target.files[0])} />
        </div>
        
        <div>
          <label style={{ display: 'block', fontWeight: 'bold' }}>Story Images</label>
          <input required type="file" accept="image/*" multiple onChange={e => setStoryImages(Array.from(e.target.files))} />
        </div>
        
        <button type="submit" disabled={loading} style={{ padding: '10px 20px', background: '#007bff', color: '#fff', border: 'none', borderRadius: 5, cursor: 'pointer', marginTop: 10 }}>
          {loading ? 'Creating...' : 'Create Story'}
        </button>
      </form>
    </div>
  );
}
