import React, { useState } from 'react';
import { theme } from '../theme/theme';
import type { ScreenId } from '../types/navigation';
import { GreetingHeader } from '../components/TopBar';
import { MOISTURE_TREND, USER_PROFILE } from '../data/mockData';

interface NeuroIrrigationScreenProps {
  onNavigate: (screen: ScreenId) => void;
}

export const NeuroIrrigationScreen: React.FC<NeuroIrrigationScreenProps> = ({ onNavigate }) => {
  const [irrigationStarted, setIrrigationStarted] = useState(false);

  return (
    <div style={{ paddingBottom: '24px' }}>
      <GreetingHeader onOpenNotifications={() => onNavigate('notifications')} />

      <div style={{ padding: '4px 16px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
        {/* Header */}
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div>
            <h1
              style={{
                fontSize: '20px',
                fontWeight: 700,
                lineHeight: '26px',
                letterSpacing: '-0.025em',
                color: theme.colors.textPrimary,
              }}
            >
              NeuroIrrigation
            </h1>
            <p style={{ fontSize: '12px', fontWeight: 500, color: theme.colors.textGray }}>
              Smart Irrigation &amp; Water Management
            </p>
          </div>
          <div style={{ textAlign: 'right' }}>
            <div style={{ fontSize: '12px', fontWeight: 700, color: theme.colors.textDark }}>
              {USER_PROFILE.farmName}
            </div>
            <div style={{ fontSize: '11px', color: theme.colors.textSubtle }}>{USER_PROFILE.farmLocation}</div>
          </div>
        </div>

        {/* Blue Hero Card */}
        <div
          style={{
            borderRadius: theme.radii.card,
            background: 'linear-gradient(145deg, #1E73BE 0%, #155897 100%)',
            padding: '18px',
            color: theme.colors.white,
            boxShadow: '0 12px 28px rgba(27, 104, 178, 0.25)',
          }}
        >
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: '10px' }}>
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Soil Moisture</div>
              <div style={{ fontSize: '22px', fontWeight: 800, marginTop: '4px' }}>32%</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Water Today</div>
              <div style={{ fontSize: '22px', fontWeight: 800, marginTop: '4px' }}>2,400L</div>
            </div>
            <div>
              <div style={{ fontSize: '10px', color: 'rgba(255,255,255,0.78)' }}>Last Irrigation</div>
              <div style={{ fontSize: '11px', fontWeight: 700, marginTop: '10px', lineHeight: '14px' }}>
                Nov 23, 10:30 AM
              </div>
            </div>
          </div>
        </div>

        {/* 4 Quick Action Tiles */}
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: '8px' }}>
          {[
            { label: 'Irrigation\nSchedule', icon: theme.icons.calendar },
            { label: 'Zone\nControl', icon: theme.icons.waterDropFilled },
            { label: 'Water\nUsage', icon: theme.icons.lavenderDroplet },
            { label: 'Irrigation\nSettings', icon: theme.icons.settings },
          ].map((action) => (
            <button
              key={action.label}
              className="card-flat"
              style={{
                padding: '10px 6px',
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                gap: '6px',
                textAlign: 'center',
              }}
            >
              <img src={action.icon} alt="" style={{ width: 18, height: 18 }} />
              <span
                style={{
                  fontSize: '10px',
                  fontWeight: 600,
                  lineHeight: '13px',
                  color: theme.colors.textCharcoal,
                  whiteSpace: 'pre-line',
                }}
              >
                {action.label}
              </span>
            </button>
          ))}
        </div>

        {/* Irrigation Recommendation Card */}
        <div
          className="card-flat"
          style={{
            padding: '16px',
            backgroundColor: theme.colors.primaryTintSoft,
            borderColor: theme.colors.primaryBorder,
          }}
        >
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <h2 style={{ fontSize: '14.5px', fontWeight: 700, color: '#151D22' }}>Irrigation Recommendation</h2>
            <span
              className="pill-badge"
              style={{
                backgroundColor: theme.colors.white,
                color: theme.colors.primaryDeep,
                border: `1px solid ${theme.colors.primaryBorder}`,
              }}
            >
              Tomato • Flowering
            </span>
          </div>

          <div style={{ fontSize: '14px', fontWeight: 700, color: '#166E3A', marginTop: '8px' }}>
            {irrigationStarted ? 'Irrigation Active (Zone E2)' : 'Irrigate in 2 hours'}
          </div>
          <p style={{ fontSize: '12px', lineHeight: '19px', color: '#364A3E', marginTop: '4px' }}>
            Soil moisture is at 32%. Irrigation of ~8.5 mm is recommended for optimal crop growth.
          </p>

          <button
            className="btn-primary"
            style={{ marginTop: '12px', height: '40px' }}
            onClick={() => setIrrigationStarted((v) => !v)}
          >
            {irrigationStarted ? 'Pause Irrigation' : 'Start Irrigation Now'}
          </button>
        </div>

        {/* Moisture Trend Chart */}
        <div className="card-flat" style={{ padding: '16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '12px' }}>
            <h2 style={{ fontSize: '15px', fontWeight: 700, color: theme.colors.textPrimary }}>Moisture Trend</h2>
            <span
              style={{
                fontSize: '12px',
                fontWeight: 600,
                color: '#484F59',
                backgroundColor: theme.colors.bgSoft,
                padding: '4px 10px',
                borderRadius: theme.radii.pill,
              }}
            >
              Last 7 Days
            </span>
          </div>

          <div style={{ position: 'relative', height: '140px', width: '100%' }}>
            <svg viewBox="0 0 320 120" style={{ width: '100%', height: '100%' }}>
              <defs>
                <linearGradient id="moistureGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="0%" stopColor="#1C8D48" stopOpacity="0.28" />
                  <stop offset="100%" stopColor="#1C8D48" stopOpacity="0.02" />
                </linearGradient>
              </defs>
              {[20, 45, 70, 95].map((y) => (
                <line key={y} x1="28" y1={y} x2="310" y2={y} stroke="#E2E8F0" strokeDasharray="3 3" />
              ))}
              <path
                d="M 35 48 L 80 54 L 125 60 L 170 38 L 215 52 L 260 68 L 302 78 L 302 105 L 35 105 Z"
                fill="url(#moistureGrad)"
              />
              <path
                d="M 35 48 L 80 54 L 125 60 L 170 38 L 215 52 L 260 68 L 302 78"
                fill="none"
                stroke="#1C8D48"
                strokeWidth="2.5"
                strokeLinecap="round"
                strokeLinejoin="round"
              />
              {MOISTURE_TREND.map((pt, i) => {
                const x = 35 + i * 44.5;
                const y = 105 - (pt.value - 20) * 1.9;
                return <circle key={pt.day} cx={x} cy={y} r={i === 6 ? 4.5 : 3} fill="#1C8D48" stroke="#fff" strokeWidth="1.5" />;
              })}
            </svg>
            <div
              style={{
                position: 'absolute',
                right: 6,
                top: 46,
                backgroundColor: theme.colors.primary,
                color: theme.colors.white,
                fontSize: '10px',
                fontWeight: 700,
                padding: '2px 6px',
                borderRadius: '6px',
              }}
            >
              32%
            </div>
          </div>

          <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: '4px', paddingLeft: '20px' }}>
            {MOISTURE_TREND.map((pt) => (
              <span key={pt.day} style={{ fontSize: '9.5px', color: theme.colors.textLight }}>
                {pt.day}
              </span>
            ))}
          </div>
        </div>

        {/* Bottom KPI Row */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '10px' }}>
          <div className="card-flat" style={{ padding: '14px' }}>
            <div style={{ fontSize: '11px', fontWeight: 600, color: theme.colors.textMuted }}>
              Water Use Efficiency
            </div>
            <div style={{ display: 'flex', alignItems: 'baseline', gap: '8px', marginTop: '6px' }}>
              <span style={{ fontSize: '18px', fontWeight: 800, color: '#11181D' }}>86%</span>
              <span style={{ fontSize: '10.5px', fontWeight: 700, color: '#198944' }}>Good</span>
            </div>
          </div>
          <div className="card-flat" style={{ padding: '14px' }}>
            <div style={{ fontSize: '11px', fontWeight: 600, color: theme.colors.textMuted }}>
              Estimated Water Saving
            </div>
            <div style={{ fontSize: '15px', fontWeight: 800, color: '#198843', marginTop: '8px' }}>
              ~420 L / week
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
