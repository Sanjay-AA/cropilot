import React, { useState } from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';

interface FarmRegistrationScreenProps {
  onBack: () => void;
  onNavigate: (screen: ScreenId) => void;
}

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

const labelStyle: React.CSSProperties = {
  display: 'block',
  fontSize: '12px',
  fontWeight: 600,
  color: theme.colors.textPrimary,
  marginBottom: '6px',
};

export const FarmRegistrationScreen: React.FC<FarmRegistrationScreenProps> = ({
  onBack,
  onNavigate,
}) => {
  const [farmName, setFarmName] = useState('');
  const [ownerName, setOwnerName] = useState('');
  const [contact, setContact] = useState('');
  const [farmType, setFarmType] = useState('Mixed Crop Farm');
  const [totalArea, setTotalArea] = useState('');
  const [areaUnit, setAreaUnit] = useState('Acres');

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
          Step 1 of 2
        </span>
      </div>

      {/* Stepper */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
          <span
            style={{
              width: 22,
              height: 22,
              borderRadius: '50%',
              backgroundColor: theme.colors.primary,
              color: theme.colors.white,
              fontSize: '11px',
              fontWeight: 700,
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            1
          </span>
          <span style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.textPrimary }}>
            Farm Information
          </span>
        </div>
        <div style={{ flex: 1, height: 2, backgroundColor: theme.colors.borderGray }} />
        <div style={{ display: 'flex', alignItems: 'center', gap: '6px' }}>
          <span
            style={{
              width: 22,
              height: 22,
              borderRadius: '50%',
              backgroundColor: theme.colors.bgSoft,
              color: theme.colors.textMuted,
              fontSize: '11px',
              fontWeight: 700,
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
            }}
          >
            2
          </span>
          <span style={{ fontSize: '12px', fontWeight: 500, color: theme.colors.textMuted }}>Plot Details</span>
        </div>
      </div>

      <div>
        <h1 style={{ fontSize: '22px', fontWeight: 700, color: theme.colors.textPrimary }}>Register Your Farm</h1>
        <p style={{ fontSize: '12.5px', color: theme.colors.textMuted, marginTop: '3px' }}>
          Let&apos;s get your farm set up for smarter agricultural decisions.
        </p>
      </div>

      {/* Farm Details */}
      <div className="card-flat" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Farm Details</h2>

        <div>
          <label style={labelStyle}>Farm Name *</label>
          <input
            style={inputStyle}
            value={farmName}
            onChange={(e) => setFarmName(e.target.value)}
            placeholder="Enter your farm name"
          />
        </div>

        <div>
          <label style={labelStyle}>Farm Owner Name *</label>
          <input
            style={inputStyle}
            value={ownerName}
            onChange={(e) => setOwnerName(e.target.value)}
            placeholder="Enter owner's name"
          />
        </div>

        <div>
          <label style={labelStyle}>Contact Number *</label>
          <input
            style={inputStyle}
            value={contact}
            onChange={(e) => setContact(e.target.value)}
            placeholder="Enter mobile number"
          />
        </div>

        <div>
          <label style={labelStyle}>Farm Type *</label>
          <select style={inputStyle} value={farmType} onChange={(e) => setFarmType(e.target.value)}>
            <option>Mixed Crop Farm</option>
            <option>Irrigated Row Crops</option>
            <option>Orchard / Horticulture</option>
          </select>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div>
            <label style={labelStyle}>Total Farm Area *</label>
            <input
              style={inputStyle}
              value={totalArea}
              onChange={(e) => setTotalArea(e.target.value)}
              placeholder="Enter area"
            />
          </div>
          <div>
            <label style={labelStyle}>Area Unit *</label>
            <select style={inputStyle} value={areaUnit} onChange={(e) => setAreaUnit(e.target.value)}>
              <option>Acres</option>
              <option>Hectares</option>
            </select>
          </div>
        </div>
      </div>

      {/* Farm Location */}
      <div className="card-flat" style={{ padding: '16px', display: 'flex', flexDirection: 'column', gap: '12px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Farm Location</h2>
          <button
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              gap: '5px',
              fontSize: '11.5px',
              fontWeight: 600,
              color: theme.colors.primary,
            }}
          >
            <img src={theme.icons.locate} alt="" style={{ width: 14, height: 14 }} />
            Use Current Location
          </button>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div>
            <label style={labelStyle}>Country *</label>
            <input style={inputStyle} placeholder="Enter country" />
          </div>
          <div>
            <label style={labelStyle}>State *</label>
            <input style={inputStyle} placeholder="Enter state" />
          </div>
          <div>
            <label style={labelStyle}>District *</label>
            <input style={inputStyle} placeholder="Enter district" />
          </div>
          <div>
            <label style={labelStyle}>Village / Town *</label>
            <input style={inputStyle} placeholder="Enter village / town" />
          </div>
        </div>

        <div>
          <label style={labelStyle}>PIN Code *</label>
          <input style={inputStyle} placeholder="Enter PIN code" />
        </div>

        <div
          style={{
            borderRadius: '12px',
            backgroundColor: theme.colors.bgSoft,
            padding: '10px',
            textAlign: 'center',
          }}
        >
          <img
            src={theme.icons.mapPlaceholder}
            alt="Map preview placeholder"
            style={{ width: '100%', borderRadius: '8px' }}
          />
          <div style={{ fontSize: '11px', fontWeight: 600, color: theme.colors.textSecondary, marginTop: '6px' }}>
            Map preview placeholder
          </div>
          <div style={{ fontSize: '10px', color: theme.colors.textMuted }}>No coordinates or live map data</div>
        </div>
      </div>

      {/* Add Farm Photo */}
      <div className="card-flat" style={{ padding: '16px' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Add Farm Photo</h2>
          <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>Optional</span>
        </div>
        <p style={{ fontSize: '12px', color: theme.colors.textMuted, marginTop: '4px' }}>
          Upload an image of your farm to personalize your farm dashboard.
        </p>
        <div
          style={{
            marginTop: '12px',
            padding: '16px',
            borderRadius: '12px',
            border: `1px dashed ${theme.colors.borderGray}`,
            textAlign: 'center',
            fontSize: '12px',
            color: theme.colors.textMuted,
          }}
        >
          No farm photo selected
          <div style={{ display: 'flex', gap: '10px', justifyContent: 'center', marginTop: '10px' }}>
            <button
              style={{
                padding: '7px 14px',
                borderRadius: '8px',
                backgroundColor: theme.colors.bgSoft,
                fontSize: '12px',
                fontWeight: 600,
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
              }}
            >
              <img src={theme.icons.camera} alt="" style={{ width: 15, height: 15 }} />
              Camera
            </button>
            <button
              style={{
                padding: '7px 14px',
                borderRadius: '8px',
                backgroundColor: theme.colors.bgSoft,
                fontSize: '12px',
                fontWeight: 600,
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
              }}
            >
              <img src={theme.icons.gallery} alt="" style={{ width: 15, height: 15 }} />
              Gallery
            </button>
          </div>
        </div>
      </div>

      {/* Actions */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
        <button className="btn-primary" onClick={() => onNavigate('add-plot')}>
          Continue →
        </button>
        <button
          onClick={onBack}
          style={{
            width: '100%',
            height: 42,
            borderRadius: '12px',
            backgroundColor: theme.colors.white,
            border: `1px solid ${theme.colors.borderGray}`,
            fontSize: '13px',
            fontWeight: 600,
            color: theme.colors.textSecondary,
          }}
        >
          Save as Draft
        </button>
      </div>
    </div>
  );
};
