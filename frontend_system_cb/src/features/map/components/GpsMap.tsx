import React from 'react';
import { MapContainer, TileLayer, Marker, Popup } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { useSyncStore } from '../../../store/useSyncStore';
import { Compass } from 'lucide-react';

// Setup custom SVG marker icons to avoid Vite bundle issues and match visual style
const createCustomIcon = (status: string) => {
  let color = '#10b981'; // online
  if (status === 'offline') color = '#ef4444';
  if (status === 'syncing') color = '#3b82f6';
  if (status === 'waiting') color = '#f59e0b';

  return L.divIcon({
    html: `
      <div style="
        background-color: ${color}; 
        width: 14px; 
        height: 14px; 
        border-radius: 50%; 
        border: 2px solid white;
        box-shadow: 0 0 8px ${color};
      "></div>
    `,
    className: 'custom-leaflet-icon',
    iconSize: [14, 14],
    iconAnchor: [7, 7]
  });
};

export const GpsMap: React.FC = () => {
  const { advisors } = useSyncStore();

  // Mock coordinates for regions for demo purposes
  // Pucallpa / Atalaya / Satipo central coords
  const regionCoords: Record<string, [number, number]> = {
    'Pucallpa': [-8.3791, -74.5539],
    'Pucallpa (Central)': [-8.3791, -74.5539],
    'Atalaya': [-10.7303, -73.7533],
    'Satipo': [-11.2522, -74.6381],
    'Puerto Bermúdez': [-10.2974, -74.9358],
    'Sepahua': [-11.1476, -73.0453]
  };

  // Center coordinate (Pucallpa / central Peru region)
  const defaultCenter: [number, number] = [-9.5, -74.5];

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', height: '100vh', width: '100%', backgroundColor: 'var(--bg-primary)' }}>
      <div>
        <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <Compass size={24} style={{ color: 'var(--accent-cyan)' }} />
          <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Monitoreo GPS de Asesores</h1>
        </div>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
          Visualización en tiempo real de la ubicación geográfica de los asesores en campo.
        </p>
      </div>

      <div className="glass-card" style={{ flexGrow: 1, padding: '0.5rem', overflow: 'hidden', display: 'flex', flexDirection: 'column', minHeight: '450px' }}>
        <MapContainer 
          center={defaultCenter} 
          zoom={7} 
          style={{ width: '100%', height: '100%', minHeight: '400px' }}
        >
          <TileLayer
            attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
            url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          />
          {advisors.map(advisor => {
            const advWithGps = advisor as any;
            
            // Cleanly parse coordinate fields to numbers to prevent Leaflet string-tuple errors
            const rawLat = advWithGps.lat != null ? parseFloat(advWithGps.lat) : NaN;
            const rawLon = advWithGps.lon != null ? parseFloat(advWithGps.lon) : NaN;
            
            const hasRealGps = !isNaN(rawLat) && !isNaN(rawLon);
            const coords: [number, number] = hasRealGps
              ? [rawLat, rawLon]
              : (regionCoords[advisor.region] || defaultCenter);
            
            // Apply stable pseudo-random offset using hash to prevent jittering on render
            const finalCoords: [number, number] = hasRealGps
              ? coords
              : (() => {
                  const hash = (advisor.id || '').split('').reduce((acc, char) => acc + char.charCodeAt(0), 0);
                  const latOffset = ((hash * 17) % 100 - 50) / 1000; // range [-0.05, 0.05]
                  const lonOffset = ((hash * 31) % 100 - 50) / 1000; // range [-0.05, 0.05]
                  return [coords[0] + latOffset, coords[1] + lonOffset];
                })();

            // Use position in key to force React-Leaflet to reposition the marker on position update
            const markerKey = `${advisor.id}-${finalCoords[0].toFixed(5)}-${finalCoords[1].toFixed(5)}`;

            return (
              <Marker 
                key={markerKey} 
                position={finalCoords} 
                icon={createCustomIcon(advisor.status)}
              >
                <Popup>
                  <div style={{ fontFamily: 'var(--font-sans)', color: '#111' }}>
                    <h4 style={{ margin: 0, fontWeight: 700, fontSize: '0.9rem' }}>{advisor.name}</h4>
                    <p style={{ margin: '0.2rem 0', fontSize: '0.75rem', color: '#666' }}>Región: <strong>{advisor.region}</strong></p>
                    <p style={{ margin: '0.2rem 0', fontSize: '0.75rem', color: '#666' }}>Estado: <strong>{advisor.status.toUpperCase()}</strong></p>
                    <p style={{ margin: '0.2rem 0', fontSize: '0.75rem', color: '#666' }}>Dispositivo: {advisor.deviceModel} ({advisor.network})</p>
                  </div>
                </Popup>
              </Marker>
            );
          })}
        </MapContainer>
      </div>
    </div>
  );
};

export default GpsMap;
