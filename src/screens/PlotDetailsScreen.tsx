import React from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';
import { SubScreenHeader } from '../components/TopBar';
import { USER_PROFILE } from '../data/mockData';

interface PlotDetailsScreenProps {
  onBack: () => void;
  onNavigate: (screen: ScreenId) => void;
}

export const PlotDetailsScreen: React.FC<PlotDetailsScreenProps> = ({ onBack, onNavigate }) => {
  return (
    <div style={{ paddingBottom: '24px' }}>
      <SubScreenHeader
        title="Plot Details"
        subtitle={`${USER_PROFILE.farmName} · ${USER_PROFILE.farmLocation}`}
        onBack={onBack}
        rightSlot={
          <button
            onClick={() => onNavigate('add-plot')}
            style={{
              padding: '6px 12px',
              borderRadius: theme.radii.pill,
              backgroundColor: theme.colors.white,
              border: `1px solid ${theme.colors.borderGray}`,
              fontSize: '12px',
              fontWeight: 600,
              color: theme.colors.textPrimary,
            }}
          >
            Edit Plot
          </button>
        }
      />

      <div style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
        <div style={{ fontSize: '12px', color: theme.colors.textMuted }}>
          North Field / Zone A · Tomato · 2.0 acres
        </div>

        {/* Tab Switcher */}
        <div
          style={{
            display: 'grid',
            gridTemplateColumns: '1fr 1fr',
            backgroundColor: theme.colors.bgSoft,
            padding: '4px',
            borderRadius: '12px',
          }}
        >
          <button
            style={{
              padding: '7px',
              borderRadius: '9px',
              backgroundColor: theme.colors.white,
              color: theme.colors.primary,
              fontSize: '12px',
              fontWeight: 700,
              boxShadow: theme.shadows.subtle,
            }}
          >
            Overview
          </button>
          <button
            onClick={() => onNavigate('activity-history')}
            style={{
              padding: '7px',
              borderRadius: '9px',
              color: theme.colors.textMuted,
              fontSize: '12px',
              fontWeight: 500,
            }}
          >
            Activity History
          </button>
        </div>

        {/* Crop Cycle Banner */}
        <div className="card-flat" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div
              style={{
                width: 44,
                height: 44,
                borderRadius: '12px',
                backgroundColor: theme.colors.primaryTintSoft,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
              }}
            >
              <img src={theme.icons.crops.tomato} alt="" style={{ width: 28, height: 28 }} />
            </div>
            <div>
              <div style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary }}>
                North Field · Zone A
              </div>
              <div style={{ fontSize: '12px', color: theme.colors.textMuted }}>
                Tomato · Solanum lycopersicum
              </div>
            </div>
          </div>

          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'repeat(3, 1fr)',
              gap: '8px',
              marginTop: '14px',
              paddingTop: '12px',
              borderTop: `1px solid ${theme.colors.border}`,
            }}
          >
            <div>
              <div style={{ fontSize: '10px', fontWeight: 600, color: theme.colors.textMuted }}>SOWN</div>
              <div style={{ fontSize: '13.5px', fontWeight: 700, marginTop: '2px' }}>Oct 12</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', fontWeight: 600, color: theme.colors.textMuted }}>EST. HARVEST</div>
              <div style={{ fontSize: '13.5px', fontWeight: 700, marginTop: '2px' }}>Jan 25</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', fontWeight: 600, color: theme.colors.textMuted }}>CROP CYCLE</div>
              <div style={{ fontSize: '13.5px', fontWeight: 700, color: theme.colors.primary, marginTop: '2px' }}>
                Day 44
              </div>
            </div>
          </div>
        </div>

        {/* Field Orthomosaic Card */}
        <div className="card-flat" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '10px' }}>
            <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Field Orthomosaic</h2>
            <span
              className="pill-badge"
              style={{ backgroundColor: theme.colors.primaryTint, color: theme.colors.primary }}
            >
              Sentinel-2 Sync
            </span>
          </div>

          <div
            style={{
              borderRadius: '14px',
              background: 'linear-gradient(135deg, #1E4D2B 0%, #2E7D32 60%, #4CAF50 100%)',
              padding: '16px',
              color: theme.colors.white,
            }}
          >
            <div style={{ fontSize: '12px', fontWeight: 700 }}>● Zone A · Tomato</div>
            <div style={{ fontSize: '11px', opacity: 0.9, marginTop: '2px' }}>Active Zone · 88% NDVI</div>
            <div style={{ display: 'flex', gap: '8px', marginTop: '14px', fontSize: '10.5px', opacity: 0.9 }}>
              <span>■ Active Parcel</span>
              <span>■ Adjacent Zones</span>
              <span>⊕ GPS Base (RTK)</span>
            </div>
          </div>
        </div>

        {/* Crop Health Diagnosis */}
        <div className="card-flat" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>
              Crop Health Diagnosis
            </h2>
            <button
              onClick={() => onNavigate('crop-doctor')}
              style={{ fontSize: '12px', fontWeight: 600, color: theme.colors.primary }}
            >
              View Scans
            </button>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '14px', marginTop: '12px' }}>
            <div
              style={{
                width: 56,
                height: 56,
                borderRadius: '14px',
                backgroundColor: theme.colors.primaryTint,
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                color: theme.colors.primary,
                flexShrink: 0,
              }}
            >
              <span style={{ fontSize: '20px', fontWeight: 800, lineHeight: '22px' }}>88</span>
              <span style={{ fontSize: '9px', fontWeight: 700 }}>INDEX</span>
            </div>
            <div>
              <div style={{ fontSize: '13.5px', fontWeight: 700, color: theme.colors.primary }}>
                Healthy (High Vigor)
              </div>
              <p style={{ fontSize: '11.5px', lineHeight: '16px', color: theme.colors.textSecondary, marginTop: '2px' }}>
                No pathogenic foliar leaf spots or pest vectors detected. Vigorous floral canopy.
              </p>
              <div style={{ fontSize: '10px', color: theme.colors.textMuted, marginTop: '4px' }}>
                Crop Doctor · Nov 24 · 99.4% confidence
              </div>
            </div>
          </div>
        </div>

        {/* Field Conditions */}
        <div className="card-flat" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
            <h2 style={{ fontSize: '14px', fontWeight: 700, color: theme.colors.textPrimary }}>Field Conditions</h2>
            <span style={{ fontSize: '11px', fontWeight: 600, color: theme.colors.primary }}>● Telemetry Online</span>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
            <div style={{ backgroundColor: theme.colors.bgSoft, borderRadius: '12px', padding: '12px' }}>
              <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>Soil Moisture</div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: '4px', marginTop: '4px' }}>
                <span style={{ fontSize: '20px', fontWeight: 800, color: theme.colors.textPrimary }}>32</span>
                <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>% VWC</span>
              </div>
              <div style={{ fontSize: '10.5px', fontWeight: 600, color: theme.colors.primary, marginTop: '4px' }}>
                Optimal band · Loam
              </div>
            </div>

            <div style={{ backgroundColor: theme.colors.bgSoft, borderRadius: '12px', padding: '12px' }}>
              <div style={{ fontSize: '11px', color: theme.colors.textMuted }}>Temperature</div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: '4px', marginTop: '4px' }}>
                <span style={{ fontSize: '20px', fontWeight: 800, color: theme.colors.textPrimary }}>27.4</span>
                <span style={{ fontSize: '11px', color: theme.colors.textMuted }}>°C</span>
              </div>
              <div style={{ fontSize: '10.5px', fontWeight: 600, color: theme.colors.primary, marginTop: '4px' }}>
                Normal range · Station #02
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
