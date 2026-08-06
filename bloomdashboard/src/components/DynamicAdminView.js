"use client";

import React, { useState, useEffect } from 'react';

// Reusing SVG Icons
const Icon = {
  Plus: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="12" y1="5" x2="12" y2="19" />
      <line x1="5" y1="12" x2="19" y2="12" />
    </svg>
  ),
  Edit: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7" />
      <path d="M18.5 2.5a2.121 2.121 0 1 1 3 3L12 15l-4 1 1-4 9.5-9.5z" />
    </svg>
  ),
  Delete: () => (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <polyline points="3 6 5 6 21 6" />
      <path d="M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2" />
      <line x1="10" y1="11" x2="10" y2="17" />
      <line x1="14" y1="11" x2="14" y2="17" />
    </svg>
  ),
  Close: () => (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round">
      <line x1="18" y1="6" x2="6" y2="18" />
      <line x1="6" y1="6" x2="18" y2="18" />
    </svg>
  )
};

export default function DynamicAdminView({ config, supabase }) {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [formData, setFormData] = useState({});

  useEffect(() => {
    fetchData();
  }, [config]);

  const fetchData = async () => {
    setLoading(true);
    try {
      const { data: result, error } = await supabase
        .from(config.tableName)
        .select('*')
        .order('id', { ascending: false })
        .limit(100);

      if (error) throw error;
      setData(result || []);
    } catch (err) {
      console.error('Error fetching data:', err);
    }
    setLoading(false);
  };

  const handleOpenModal = (item = null) => {
    setEditingItem(item);
    if (item) {
      setFormData({ ...item });
    } else {
      setFormData({});
    }
    setIsModalOpen(true);
  };

  const handleCloseModal = () => {
    setIsModalOpen(false);
    setEditingItem(null);
    setFormData({});
  };

  const handleChange = (key, value, type) => {
    let parsedValue = value;
    if (type === 'number') parsedValue = value === '' ? '' : Number(value);
    if (type === 'boolean') parsedValue = value === 'true';
    if (type === 'array' || type === 'json') {
      try {
        parsedValue = JSON.parse(value);
      } catch (e) {
        parsedValue = value; // Keep string if invalid JSON while typing
      }
    }
    setFormData(prev => ({ ...prev, [key]: parsedValue }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingItem) {
        const { error } = await supabase
          .from(config.tableName)
          .update(formData)
          .eq('id', editingItem.id);
        if (error) throw error;
      } else {
        const { error } = await supabase
          .from(config.tableName)
          .insert([formData]);
        if (error) throw error;
      }
      handleCloseModal();
      fetchData();
    } catch (err) {
      alert('Error saving data: ' + err.message);
    }
  };

  const handleDelete = async (id) => {
    if (!confirm('Are you sure you want to delete this record?')) return;
    try {
      const { error } = await supabase
        .from(config.tableName)
        .delete()
        .eq('id', id);
      if (error) throw error;
      fetchData();
    } catch (err) {
      alert('Error deleting data: ' + err.message);
    }
  };

  const formatCellValue = (val) => {
    if (val === null || val === undefined) return '-';
    if (typeof val === 'object') return JSON.stringify(val);
    if (typeof val === 'boolean') return val ? 'Yes' : 'No';
    if (typeof val === 'string' && val.length > 50) return val.substring(0, 50) + '...';
    return String(val);
  };

  return (
    <div className="data-table-container">
      <div className="table-header-bar" style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div>
          <span className="table-title">{config.title} Data</span>
          <p className="subtitle" style={{ margin: 0 }}>Managing {config.tableName}</p>
        </div>
        <button className="primary-btn" onClick={() => handleOpenModal()}>
          <Icon.Plus /> Add New
        </button>
      </div>

      <div className="table-wrapper">
        {loading ? (
          <p>Loading data...</p>
        ) : data.length === 0 ? (
          <p>No records found in {config.tableName}.</p>
        ) : (
          <table className="dashboard-table">
            <thead>
              <tr>
                {config.columns.slice(0, 5).map(col => (
                  <th key={col.key}>{col.label}</th>
                ))}
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {data.map(item => (
                <tr key={item.id}>
                  {config.columns.slice(0, 5).map(col => (
                    <td key={col.key}>{formatCellValue(item[col.key])}</td>
                  ))}
                  <td>
                    <div className="action-buttons">
                      <button className="icon-btn edit-btn" onClick={() => handleOpenModal(item)}>
                        <Icon.Edit />
                      </button>
                      <button className="icon-btn delete-btn" onClick={() => handleDelete(item.id)}>
                        <Icon.Delete />
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      {isModalOpen && (
        <div className="modal-overlay">
          <div className="modal-content" style={{ maxWidth: '600px', maxHeight: '90vh', overflowY: 'auto' }}>
            <div className="modal-header">
              <h3>{editingItem ? 'Edit' : 'Add'} {config.title}</h3>
              <button className="close-btn" onClick={handleCloseModal}>
                <Icon.Close />
              </button>
            </div>
            <form onSubmit={handleSubmit} className="modal-form">
              {config.columns.map(col => {
                const val = formData[col.key];
                const displayVal = (typeof val === 'object' && val !== null) ? JSON.stringify(val) : (val !== undefined ? val : '');
                
                return (
                  <div className="form-group" key={col.key}>
                    <label>{col.label} {col.type === 'json' || col.type === 'array' ? '(JSON format)' : ''}</label>
                    {col.type === 'boolean' ? (
                      <select 
                        value={displayVal} 
                        onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                      >
                        <option value="false">No</option>
                        <option value="true">Yes</option>
                      </select>
                    ) : col.type === 'text' && displayVal.length > 50 ? (
                      <textarea
                        value={displayVal}
                        onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                        rows={3}
                      />
                    ) : (
                      <input
                        type={col.type === 'number' ? 'number' : 'text'}
                        value={displayVal}
                        onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                      />
                    )}
                  </div>
                );
              })}
              
              <div className="modal-actions">
                <button type="button" className="secondary-btn" onClick={handleCloseModal}>Cancel</button>
                <button type="submit" className="primary-btn">Save</button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
