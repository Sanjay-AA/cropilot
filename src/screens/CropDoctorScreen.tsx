import React, { useState } from 'react';
import { theme } from '../theme/theme';

const CROPS = ['Tomato', 'Potato', 'Maize', 'Rice', 'Wheat', 'General'];

interface InspectionResult {
  crop: string;
  status: string;
  confidence: string;
  note: string;
  time: string;
}

export const CropDoctorScreen: React.FC = () => {
  const [selectedCrop, setSelectedCrop] = useState('Tomato');
  const [inspections, setInspections] = useState<InspectionResult[]>([]);

  const handleSimulateScan = () => {
    setInspections((prev) => [
      {
        crop: selectedCrop,
        status: '94% Healthy',
        confidence: 'No pathogenic symptoms detected',
        note: 'Leaf color and turgor look optimal.',
        time: 'Just now',
      },
      ...prev,
    ]);
  };

  return (
    <div style={{ padding: '18px 16px 24px', display: 'flex', flexDirection: 'column', gap: '16px' }}>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div>
          <h1
            style={{
              fontSize: '24px',
              fontWeight: 700,
              lineHeight: '32px',
              letterSpacing: '-0.029em',
              color: theme.colors.textPrimary,
            }}
          >
            Crop Doctor
          </h1>
          <p style={{ fontSize: '13px', color: theme.colors.textMuted }}>AI-powered crop health analysis</p>
        </div>
        <div
          style={{
            width: 40,
            height: 40,
            borderRadius: '12px',
            backgroundColor: theme.colors.primaryTint,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          <img src={theme.icons.scan} alt="Scan" style={{ width: 22, height: 22 }} />
        </div>
      </div>

      {/* Select Your Crop */}
      <div className="card-flat" style={{ padding: '16px' }}>
        <h2 style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary }}>Select Your Crop</h2>
        <p style={{ fontSize: '12.5px', color: theme.colors.textMuted, marginTop: '2px' }}>
          Choose the crop you want to inspect.
        </p>

        <div style={{ display: 'flex', flexWrap: 'wrap', gap: '8px', marginTop: '12px' }}>
          {CROPS.map((crop) => {
            const active = selectedCrop === crop;
            return (
              <button
                key={crop}
                onClick={() => setSelectedCrop(crop)}
                style={{
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '6px',
                  padding: '8px 14px',
                  borderRadius: theme.radii.pill,
                  backgroundColor: active ? theme.colors.primary : theme.colors.bgSoft,
                  color: active ? theme.colors.white : theme.colors.textPrimary,
                  fontSize: '12.5px',
                  fontWeight: 600,
                }}
              >
                {active && (
                  <img
                    src={theme.icons.check}
                    alt=""
                    style={{ width: 13, height: 13, filter: 'brightness(0) invert(1)' }}
                  />
                )}
                {crop}
              </button>
            );
          })}
        </div>
      </div>

      {/* Scan Your Plant Leaf */}
      <div className="card-flat" style={{ padding: '22px 18px', textAlign: 'center' }}>
        <div
          style={{
            width: 52,
            height: 52,
            borderRadius: '16px',
            backgroundColor: theme.colors.primaryTint,
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            margin: '0 auto 12px',
          }}
        >
          <img src={theme.icons.scan} alt="" style={{ width: 26, height: 26 }} />
        </div>
        <h2 style={{ fontSize: '20px', fontWeight: 600, lineHeight: '28px', color: theme.colors.textPrimary }}>
          Scan Your Plant Leaf
        </h2>
        <p style={{ fontSize: '13.5px', lineHeight: '20px', color: theme.colors.textMuted, marginTop: '4px' }}>
          Capture a clear image of the affected leaf for inspection.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: '10px', marginTop: '16px' }}>
          <button className="btn-primary" onClick={handleSimulateScan}>
            <img
              src={theme.icons.camera}
              alt=""
              style={{ width: 18, height: 18, filter: 'brightness(0) invert(1)' }}
            />
            Camera · Take a photo
          </button>

          <button
            onClick={handleSimulateScan}
            style={{
              width: '100%',
              height: 44,
              borderRadius: '12px',
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.borderGray}`,
              color: theme.colors.textPrimary,
              fontWeight: 600,
              fontSize: '13px',
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              gap: '8px',
            }}
          >
            <img src={theme.icons.gallery} alt="" style={{ width: 18, height: 18 }} />
            Gallery · Upload image
          </button>
        </div>

        <p style={{ fontSize: '11.5px', lineHeight: '17px', color: theme.colors.textMuted, marginTop: '14px' }}>
          For best results, capture the leaf in natural lighting with the affected area clearly visible.
        </p>
      </div>

      {/* Recent Inspections */}
      <div>
        <h2 style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary, marginBottom: '10px' }}>
          Recent Inspections
        </h2>

        {inspections.length === 0 ? (
          <div className="card-flat" style={{ padding: '24px 16px', textAlign: 'center' }}>
            <img src={theme.icons.history} alt="" style={{ width: 28, height: 28, margin: '0 auto 8px' }} />
            <div style={{ fontSize: '14px', fontWeight: 600, color: theme.colors.textPrimary }}>
              No inspections yet
            </div>
            <p style={{ fontSize: '12px', color: theme.colors.textMuted, marginTop: '4px' }}>
              Your previous leaf inspections will appear here.
            </p>
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {inspections.map((item, idx) => (
              <div key={idx} className="card-flat" style={{ padding: '14px', textAlign: 'left' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>
                    {item.crop} Leaf Scan
                  </span>
                  <span
                    className="pill-badge"
                    style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
                  >
                    {item.status}
                  </span>
                </div>
                <p style={{ fontSize: '12px', color: theme.colors.textSecondary, marginTop: '4px' }}>
                  {item.confidence} • {item.note}
                </p>
                <span style={{ fontSize: '10.5px', color: theme.colors.textLight }}>{item.time}</span>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
};
