"use client";

import React, { useState, useEffect } from 'react';
import { Plus, Edit2, Trash2, X, Search, Filter, Download, Upload, Eye } from 'lucide-react';

export default function DynamicAdminView({ config, supabase }) {
  const [data, setData] = useState([]);
  const [loading, setLoading] = useState(true);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [editingItem, setEditingItem] = useState(null);
  const [formData, setFormData] = useState({});
  const [isViewModalOpen, setIsViewModalOpen] = useState(false);
  const [viewingItem, setViewingItem] = useState(null);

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

  const handleOpenViewModal = (item) => {
    setViewingItem(item);
    setIsViewModalOpen(true);
  };

  const handleCloseViewModal = () => {
    setIsViewModalOpen(false);
    setViewingItem(null);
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
    if (val === null || val === undefined) return <span className="text-muted">-</span>;
    if (typeof val === 'boolean') return <span className={`status-badge ${val ? 'badge-success' : 'badge-default'}`}>{val ? 'Yes' : 'No'}</span>;
    if (typeof val === 'object') return <span style={{ fontFamily: 'monospace', fontSize: '11px', color: 'var(--accent-mint)' }}>{JSON.stringify(val).substring(0, 30)}...</span>;
    if (typeof val === 'string' && val.length > 40) return val.substring(0, 40) + '...';
    return String(val);
  };

  return (
    <div className="premium-table-container">
      <div className="table-toolbar">
        <div className="table-toolbar-left">
          <div className="search-mockup" style={{ width: '220px', background: 'var(--bg-page)' }}>
            <Search size={14} />
            <span>Search {config.title}...</span>
          </div>
          <button className="btn btn-secondary">
            <Filter size={14} /> Filter
          </button>
        </div>
        <div className="table-toolbar-right">
          <button className="icon-btn" title="Export JSON">
            <Download size={16} />
          </button>
          <button className="icon-btn" title="Import JSON">
            <Upload size={16} />
          </button>
          <button className="btn btn-primary" onClick={() => handleOpenModal()}>
            <Plus size={16} /> Add New
          </button>
        </div>
      </div>

      <div className="premium-table-wrapper">
        {loading ? (
          <div className="empty-state">
            <div className="empty-icon"><Search size={24} /></div>
            <h3 className="empty-title">Loading data...</h3>
            <p className="empty-desc">Fetching records for {config.tableName}.</p>
          </div>
        ) : data.length === 0 ? (
          <div className="empty-state">
            <div className="empty-icon"><Filter size={24} /></div>
            <h3 className="empty-title">No {config.title} Yet</h3>
            <p className="empty-desc">Create your first record and it will appear here instantly.</p>
            <button className="btn btn-primary" onClick={() => handleOpenModal()}>
              <Plus size={16} /> Add {config.title}
            </button>
          </div>
        ) : (
          <table className="premium-table">
            <thead>
              <tr>
                {config.columns.slice(0, 5).map(col => (
                  <th key={col.key}>{col.label}</th>
                ))}
                <th style={{ textAlign: 'right' }}>Actions</th>
              </tr>
            </thead>
            <tbody>
              {data.map(item => (
                <tr key={item.id}>
                  {config.columns.slice(0, 5).map(col => (
                    <td key={col.key}>{formatCellValue(item[col.key])}</td>
                  ))}
                  <td>
                    <div className="actions-cell" style={{ justifyContent: 'flex-end' }}>
                      <button className="action-icon-btn view" style={{ color: 'var(--accent-blue)' }} onClick={() => handleOpenViewModal(item)} title="View Details">
                        <Eye size={14} />
                      </button>
                      <button className="action-icon-btn edit" onClick={() => handleOpenModal(item)} title="Edit">
                        <Edit2 size={14} />
                      </button>
                      <button className="action-icon-btn delete" onClick={() => handleDelete(item.id)} title="Delete">
                        <Trash2 size={14} />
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
        <div className="drawer-overlay">
          <div className="drawer-content">
            <div className="drawer-header">
              <h3 className="drawer-title">{editingItem ? 'Edit' : 'Add'} {config.title}</h3>
              <button className="icon-btn" onClick={handleCloseModal}>
                <X size={18} />
              </button>
            </div>
            
            <form onSubmit={handleSubmit} style={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
              <div className="drawer-body">
                <div className="form-section">
                  <div className="form-section-title">General Information</div>
                  <div className="form-grid">
                    {config.columns.map(col => {
                      const val = formData[col.key];
                      const displayVal = (typeof val === 'object' && val !== null) ? JSON.stringify(val) : (val !== undefined ? val : '');
                      
                      const isFullWidth = col.type === 'textarea' || col.type === 'json' || col.type === 'array' || displayVal.length > 50;

                      return (
                        <div className={`form-group ${isFullWidth ? 'form-group-full' : ''}`} key={col.key}>
                          <label className="form-label">{col.label} {col.type === 'json' || col.type === 'array' ? '(JSON format)' : ''}</label>
                          {col.description && (
                            <div style={{ fontSize: '11px', color: 'var(--text-muted)', marginBottom: '8px', marginTop: '-4px', lineHeight: '1.4' }}>
                              {col.description}
                            </div>
                          )}
                          {col.type === 'boolean' ? (
                            <select 
                              className="form-select"
                              value={displayVal} 
                              onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                            >
                              <option value="false">No</option>
                              <option value="true">Yes</option>
                            </select>
                          ) : col.type === 'text' && displayVal.length > 50 ? (
                            <textarea
                              className="form-textarea"
                              value={displayVal}
                              onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                              rows={4}
                              placeholder={col.type === 'array' ? '["item1", "item2"]' : col.type === 'json' ? '{"key": "value"}' : ''}
                            />
                          ) : (
                            <input
                              className="form-input"
                              type={col.type === 'number' ? 'number' : 'text'}
                              value={displayVal}
                              onChange={(e) => handleChange(col.key, e.target.value, col.type)}
                              placeholder={col.type === 'array' ? '["item1", "item2"]' : col.type === 'json' ? '{"key": "value"}' : ''}
                            />
                          )}
                        </div>
                      );
                    })}
                  </div>
                </div>
              </div>
              
              <div className="drawer-footer">
                <button type="button" className="btn btn-secondary" onClick={handleCloseModal}>Cancel</button>
                <button type="submit" className="btn btn-primary">Save Changes</button>
              </div>
            </form>
          </div>
        </div>
      )}

      {isViewModalOpen && viewingItem && (
        <div className="drawer-overlay">
          <div className="drawer-content">
            <div className="drawer-header">
              <h3 className="drawer-title">{config.title} Details</h3>
              <button className="icon-btn" onClick={handleCloseViewModal}>
                <X size={18} />
              </button>
            </div>
            <div className="drawer-body">
              <div className="form-section">
                <div className="form-section-title">Record Information</div>
                <div className="form-grid">
                  {config.columns.map(col => {
                    const val = viewingItem[col.key];
                    const displayVal = (typeof val === 'object' && val !== null) ? JSON.stringify(val, null, 2) : (val !== undefined && val !== null ? String(val) : '-');
                    const isFullWidth = col.type === 'textarea' || col.type === 'json' || col.type === 'array' || displayVal.length > 50;

                    return (
                      <div className={`form-group ${isFullWidth ? 'form-group-full' : ''}`} key={col.key}>
                        <label className="form-label" style={{ color: 'var(--text-muted)' }}>{col.label}</label>
                        <div style={{ 
                          padding: '12px 16px', 
                          background: 'var(--bg-page)', 
                          borderRadius: '12px', 
                          border: '1px solid var(--border-color)',
                          fontSize: '14px',
                          color: 'var(--text-main)',
                          whiteSpace: 'pre-wrap',
                          wordBreak: 'break-word',
                          fontFamily: (col.type === 'json' || col.type === 'array') ? 'monospace' : 'inherit'
                        }}>
                          {displayVal}
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            </div>
            <div className="drawer-footer">
              <button type="button" className="btn btn-primary" onClick={handleCloseViewModal}>Close</button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
