import React, { useState } from 'react';
import { theme } from '../theme/theme';
import { USER_PROFILE } from '../data/mockData';

interface AddPlotScreenProps {
  onBack: () => void;
  onComplete: () => void;
}

const CROP_OPTIONS = [
  { name: 'Tomato', icon: theme.icons.crops.tomato },
  { name: 'Green Gram', icon: theme.icons.crops.greenGram },
  { name: 'Black Gram', icon: theme.icons.crops.blackGram },
  { name: 'Maize', icon: theme.icons.crops.maize },
  { name: 'Rice', icon: theme.icons.crops.rice },
  { name: 'Wheat', icon: theme.icons.crops.wheat },
  { name: 'Potato', icon: theme.icons.crops.potato },
  { name: 'Chilli', icon: theme.icons.crops.chilli },
  { name: 'Other', icon: theme.icons.crops.other },
];

const inputStyle: React.CSSProperties = {
  width: '100%',
  height: 42,
  borderRadius: '10px',
  border: `1px solid ${theme.colors.borderGray}`,
  padding: '0 12px',
  fontSize: '13px',
  color: theme.colors.textPrimary,
  backgroundColor: theme.colors.white,
  outline: 'none',
};

export const AddPlotScreen: React.FC<AddPlotScreenProps> = ({ onBack, onComplete }) => {
  const [selectedCrop, setSelectedCrop] = useState('Tomato');
  const [plotName, setPlotName] = useState('');
  const [plotArea, setPlotArea] = useState('');

  return (
    <div style={{ padding: '14px 16px 28px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
      {/* Top Bar */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
          <button
            onClick={onBack}
            aria-label="Back"
            style={{
              width: 34,
              height: 34,
              borderRadius: theme.radii.pill,
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.border}`,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            <img src={theme.icons.back} alt="" style={{ width: 16, height: 16 }} />
          </button>
          <span style={{ fontSize: '13px', fontWeight: 700, color: theme.colors.textPrimary }}>CROPILOT</span>
        </div>
        <span
          className="pill-badge"
          style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
        >
          Step 2 of 2
        </span>
      </div>

      <div>
        <h1 style={{ fontSize: '22px', fontWeight: 700, color: theme.colors.textPrimary }}>Add Your First Plot</h1>
        <p style={{ fontSize: '12.5px', color: theme.colors.textMuted, marginTop: '3px' }}>
          Divide your farm into plots to manage individual crops and field conditions.
        </p>
      </div>

      {/* Registered Farm Banner */}
      <div
        className="card-flat"
        style={{
          padding: '12px 14px',
          backgroundColor: theme.colors.primaryTintSoft,
          borderColor: theme.colors.primaryBorder,
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
        }}
      >
        <div>
          <div style={{ fontSize: '9.5px', fontWeight: 700, color: theme.colors.primary, letterSpacing: '0.04em' }}>
            REGISTERED FARM
          </div>
          <div style={{ fontSize: '13.5px', fontWeight: 700, color: theme.colors.textPrimary }}>
            {USER_PROFILE.farmName}
          </div>
          <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>{USER_PROFILE.farmLocation}</div>
        </div>
        <span
          className="pill-badge"
          style={{ backgroundColor: theme.colors.white, color: theme.colors.primary }}
        >
          SAMPLE
        </span>
      </div>

      {/* Plot Details */}
      <div className="card-flat" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Plot Details</h2>

        <div>
          <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
            Plot Name *
          </label>
          <input
            style={inputStyle}
            value={plotName}
            onChange={(e) => setPlotName(e.target.value)}
            placeholder="Enter plot name"
          />
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
              Plot Area *
            </label>
            <input
              style={inputStyle}
              value={plotArea}
              onChange={(e) => setPlotArea(e.target.value)}
              placeholder="Enter area"
            />
          </div>
          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
              Area Unit *
            </label>
            <select style={inputStyle}>
              <option>Acres</option>
              <option>Hectares</option>
            </select>
          </div>
        </div>

        <div>
          <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
            Plot Type *
          </label>
          <select style={inputStyle}>
            <option>Open Field</option>
            <option>Polyhouse / Greenhouse</option>
            <option>Terrace Plot</option>
          </select>
        </div>

        <div>
          <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
            Plot Description · Optional
          </label>
          <input style={inputStyle} placeholder="Add a note about this plot" />
        </div>
      </div>

      {/* What are you growing? */}
      <div className="card-flat" style={{ padding: '16px' }}>
        <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>What are you growing?</h2>
        <p style={{ fontSize: '12px', color: theme.colors.textMuted, marginTop: '2px' }}>
          Choose the primary crop cultivated in this plot.
        </p>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '8px', marginTop: '12px' }}>
          {CROP_OPTIONS.map((crop) => {
            const active = selectedCrop === crop.name;
            return (
              <button
                key={crop.name}
                onClick={() => setSelectedCrop(crop.name)}
                style={{
                  padding: '10px 6px',
                  borderRadius: '12px',
                  border: active ? `1.5px solid ${theme.colors.primary}` : `1px solid ${theme.colors.borderGray}`,
                  backgroundColor: active ? theme.colors.primaryTintSoft : theme.colors.white,
                  display: 'flex',
                  flexDirection: 'column',
                  alignItems: 'center',
                  gap: '6px',
                }}
              >
                <img src={crop.icon} alt={crop.name} style={{ width: 28, height: 28 }} />
                <span
                  style={{
                    fontSize: '11px',
                    fontWeight: active ? 700 : 500,
                    color: active ? theme.colors.primary : theme.colors.textPrimary,
                  }}
                >
                  {crop.name}
                </span>
              </button>
            );
          })}
        </div>
      </div>

      {/* Crop Details */}
      <div className="card-flat" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Crop Details</h2>
          <span
            className="pill-badge"
            style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
          >
            {selectedCrop}
          </span>
        </div>

        <div>
          <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
            Growth Stage *
          </label>
          <select style={inputStyle}>
            <option>Flowering</option>
            <option>Seedling</option>
            <option>Vegetative</option>
            <option>Fruiting</option>
          </select>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
              Planting Date *
            </label>
            <input type="date" style={inputStyle} defaultValue="2025-10-12" />
          </div>
          <div>
            <label style={{ display: 'block', fontSize: '12px', fontWeight: 600, marginBottom: '6px' }}>
              Expected Harvest
            </label>
            <input type="date" style={inputStyle} defaultValue="2026-01-25" />
          </div>
        </div>
      </div>

      <button className="btn-primary" onClick={onComplete}>
        Save &amp; Create Plot
      </button>
    </div>
  );
};
