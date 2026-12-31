import React, { useEffect, useState } from 'react';
import { Download, Plus, Trash2, CheckCircle2, XCircle, FileArchive } from 'lucide-react';
import { getToken } from '../../services/auth';

interface AppVersion {
  id: number;
  version_code: number;
  version_name: string;
  description: string;
  apk_filename: string;
  activo: boolean;
  created_at: string;
  apk_url: string;
}

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

const VersionsManagement: React.FC = () => {
  const [versions, setVersions] = useState<AppVersion[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Form states
  const [versionCode, setVersionCode] = useState<string>('');
  const [versionName, setVersionName] = useState<string>('');
  const [description, setDescription] = useState<string>('');
  const [activo, setActivo] = useState(true);
  const [file, setFile] = useState<File | null>(null);
  
  const [uploadProgress, setUploadProgress] = useState<number | null>(null);
  const [isSubmitting, setIsSubmitting] = useState(false);

  const fetchVersions = async () => {
    setLoading(true);
    try {
      const res = await fetch(`${API_BASE_URL}/app/version`);
      if (res.ok) {
        const data = await res.json();
        setVersions(data);
        setError(null);
      } else {
        setError('Error al obtener el historial de versiones del servidor.');
      }
    } catch (err) {
      console.error(err);
      setError('Error de conexión con el backend.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchVersions();
  }, []);

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (e.target.files && e.target.files[0]) {
      const selectedFile = e.target.files[0];
      if (!selectedFile.name.endsWith('.apk')) {
        alert('Por favor selecciona un archivo APK válido (.apk)');
        e.target.value = '';
        setFile(null);
        return;
      }
      setFile(selectedFile);
    }
  };

  const handleUpload = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!file || !versionCode || !versionName) {
      alert('Por favor completa todos los campos y selecciona el archivo APK.');
      return;
    }

    setIsSubmitting(true);
    setUploadProgress(0);

    const formData = new FormData();
    formData.append('version_code', versionCode);
    formData.append('version_name', versionName);
    formData.append('description', description);
    formData.append('activo', activo.toString());
    formData.append('file', file);

    // Using XMLHttpRequest to monitor upload progress
    const xhr = new XMLHttpRequest();
    xhr.open('POST', `${API_BASE_URL}/app/version`);
    const token = getToken();
    if (token) xhr.setRequestHeader('Authorization', `Bearer ${token}`);

    xhr.upload.onprogress = (event) => {
      if (event.lengthComputable) {
        const percentComplete = Math.round((event.loaded / event.total) * 100);
        setUploadProgress(percentComplete);
      }
    };

    xhr.onload = async () => {
      setIsSubmitting(false);
      setUploadProgress(null);
      if (xhr.status === 200 || xhr.status === 201) {
        setVersionCode('');
        setVersionName('');
        setDescription('');
        setActivo(true);
        setFile(null);
        // Clear input element
        const fileInput = document.getElementById('apk-file') as HTMLInputElement;
        if (fileInput) fileInput.value = '';
        
        await fetchVersions();
      } else if (xhr.status === 413) {
        const mb = (file.size / 1024 / 1024).toFixed(1);
        alert(
          `El servidor rechazó el APK por su tamaño (${mb} MB).\n\n` +
          'El límite de subida del servidor (nginx: client_max_body_size) es menor que el archivo. ' +
          'Hay que aumentarlo en la configuración del servidor, o generar un APK más liviano ' +
          '(flutter build apk --release --split-per-abi y subir el app-arm64-v8a-release.apk).'
        );
      } else {
        try {
          const errData = JSON.parse(xhr.responseText);
          alert(`Error al subir la versión: ${errData.detail || 'Error desconocido'}`);
        } catch {
          alert(`Error al subir el archivo APK (HTTP ${xhr.status}).`);
        }
      }
    };

    xhr.onerror = () => {
      setIsSubmitting(false);
      setUploadProgress(null);
      alert('Error de red durante la subida del APK.');
    };

    xhr.send(formData);
  };

  const handleToggleActivo = async (id: number) => {
    try {
      const res = await fetch(`${API_BASE_URL}/app/version/${id}/activar`, {
        method: 'PUT',
      });

      if (res.ok) {
        await fetchVersions();
      } else {
        alert('No se pudo activar la versión seleccionada.');
      }
    } catch (err) {
      console.error(err);
      alert('Error de conexión.');
    }
  };

  const handleDelete = async (id: number) => {
    if (!window.confirm('¿Estás seguro de que deseas eliminar este APK y su historial?')) return;

    try {
      const res = await fetch(`${API_BASE_URL}/app/version/${id}`, {
        method: 'DELETE',
      });

      if (res.ok) {
        await fetchVersions();
      } else {
        alert('No se pudo eliminar el APK del servidor.');
      }
    } catch (err) {
      console.error(err);
      alert('Error de conexión.');
    }
  };

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', backgroundColor: 'var(--bg-primary)', minHeight: '100vh' }}>
      <div>
        <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
          <Download size={24} style={{ color: 'var(--accent-cyan)' }} />
          <h1 style={{ fontSize: '1.8rem', fontWeight: 700 }}>Actualizaciones del Aplicativo (OTA)</h1>
        </div>
        <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
          Sube nuevas versiones en formato APK. Los asesores recibirán una alerta bloqueante invitándolos a actualizar cuando la versión del servidor sea superior a la local.
        </p>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 2fr', gap: '1.5rem', alignItems: 'start' }}>
        {/* APK Upload Card */}
        <div className="glass-card" style={{ padding: '1.25rem' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600, marginBottom: '1rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Plus size={18} style={{ color: 'var(--accent-cyan)' }} />
            <span>Subir Nueva Versión</span>
          </h2>
          <form onSubmit={handleUpload} style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
            
            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
              <label htmlFor="apk-file" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Archivo APK (.apk)</label>
              <div style={{
                border: '2px dashed var(--border-color)',
                borderRadius: 'var(--border-radius-sm)',
                padding: '1.5rem',
                textAlign: 'center',
                backgroundColor: 'var(--bg-secondary)',
                cursor: 'pointer',
                position: 'relative'
              }}>
                <input
                  id="apk-file"
                  type="file"
                  accept=".apk"
                  onChange={handleFileChange}
                  style={{
                    opacity: 0,
                    position: 'absolute',
                    top: 0,
                    left: 0,
                    width: '100%',
                    height: '100%',
                    cursor: 'pointer'
                  }}
                  required
                />
                <FileArchive size={32} style={{ color: file ? 'var(--accent-cyan)' : 'var(--text-muted)', marginBottom: '0.5rem' }} />
                <p style={{ fontSize: '0.8rem', color: file ? '#fff' : 'var(--text-secondary)', fontWeight: file ? 600 : 400 }}>
                  {file ? file.name : 'Arrastra o selecciona el archivo APK'}
                </p>
                {file && (
                  <span style={{ fontSize: '0.65rem', color: 'var(--text-muted)' }}>
                    ({(file.size / (1024 * 1024)).toFixed(2)} MB)
                  </span>
                )}
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.75rem' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label htmlFor="v-code" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>
                  Código Versión (Numérico)
                  <span style={{ display: 'block', fontSize: '0.6rem', color: 'var(--text-muted)', fontWeight: 400, marginTop: '2px' }}>
                    Debe ser mayor a la versión actual de la app (ej: 2, 3...)
                  </span>
                </label>
                <input
                  id="v-code"
                  type="number"
                  placeholder="Ej: 2"
                  value={versionCode}
                  onChange={(e) => setVersionCode(e.target.value)}
                  style={{ padding: '0.6rem 0.8rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-secondary)', color: '#fff', fontSize: '0.85rem' }}
                  required
                />
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label htmlFor="v-name" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Nombre Versión (Semántico)</label>
                <input
                  id="v-name"
                  type="text"
                  placeholder="Ej: 1.0.1"
                  value={versionName}
                  onChange={(e) => setVersionName(e.target.value)}
                  style={{ padding: '0.6rem 0.8rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-secondary)', color: '#fff', fontSize: '0.85rem' }}
                  required
                />
              </div>
            </div>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
              <label htmlFor="v-desc" style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Notas de la Versión</label>
              <textarea
                id="v-desc"
                rows={4}
                placeholder="Ej: Soluciona problemas de estabilidad y añade mejoras en GPS..."
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                style={{ padding: '0.6rem 0.8rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-secondary)', color: '#fff', fontSize: '0.85rem', resize: 'vertical' }}
              />
            </div>

            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
              <input
                id="activo-ver"
                type="checkbox"
                checked={activo}
                onChange={(e) => setActivo(e.target.checked)}
                style={{ width: '16px', height: '16px', accentColor: 'var(--accent-cyan)', cursor: 'pointer' }}
              />
              <label htmlFor="activo-ver" style={{ fontSize: '0.8rem', fontWeight: 600, cursor: 'pointer' }}>Hacer versión activa de inmediato</label>
            </div>

            {uploadProgress !== null && (
              <div style={{ width: '100%', marginTop: '0.5rem' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.7rem', color: 'var(--accent-cyan)', marginBottom: '0.25rem' }}>
                  <span>Subiendo APK...</span>
                  <span>{uploadProgress}%</span>
                </div>
                <div style={{ width: '100%', height: '6px', backgroundColor: 'var(--bg-secondary)', borderRadius: '3px', overflow: 'hidden' }}>
                  <div style={{ width: `${uploadProgress}%`, height: '100%', backgroundColor: 'var(--accent-cyan)', transition: 'width 0.1s ease' }}></div>
                </div>
              </div>
            )}

            <button
              type="submit"
              disabled={isSubmitting}
              style={{
                marginTop: '0.5rem',
                padding: '0.75rem',
                background: 'var(--accent-cyan)',
                color: 'var(--bg-primary)',
                border: 'none',
                borderRadius: 'var(--border-radius-sm)',
                fontWeight: 700,
                fontSize: '0.85rem',
                cursor: 'pointer',
                opacity: isSubmitting ? 0.6 : 1,
              }}
            >
              {isSubmitting ? 'Cargando archivo...' : 'SUBIR E IMPLEMENTAR'}
            </button>
          </form>
        </div>

        {/* List Card */}
        <div className="glass-card" style={{ padding: '1.25rem', minHeight: '350px' }}>
          <h2 style={{ fontSize: '1.1rem', fontWeight: 600, marginBottom: '1rem' }}>Historial de Versiones</h2>

          {error && (
            <div style={{ padding: '0.75rem', backgroundColor: 'rgba(239, 68, 68, 0.1)', border: '1px solid rgba(239, 68, 68, 0.2)', borderRadius: 'var(--border-radius-sm)', color: '#f87171', fontSize: '0.8rem', marginBottom: '1rem' }}>
              {error}
            </div>
          )}

          {loading ? (
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>Cargando historial...</p>
          ) : versions.length === 0 ? (
            <p style={{ color: 'var(--text-muted)', fontSize: '0.85rem', textAlign: 'center', marginTop: '3.5rem' }}>
              No se han subido APKs todavía.
            </p>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.75rem' }}>
              {versions.map((ver) => (
                <div
                  key={ver.id}
                  style={{
                    padding: '1rem',
                    backgroundColor: 'var(--bg-secondary)',
                    borderRadius: 'var(--border-radius-sm)',
                    border: '1px solid var(--border-color)',
                    display: 'flex',
                    flexDirection: 'column',
                    gap: '0.5rem',
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'start', gap: '1rem' }}>
                    <div>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                        <h3 style={{ fontSize: '0.95rem', fontWeight: 700, color: '#fff' }}>
                          Versión: {ver.version_name}
                        </h3>
                        <span style={{ fontSize: '0.7rem', padding: '0.1rem 0.4rem', backgroundColor: 'var(--bg-tertiary)', borderRadius: '4px', color: 'var(--text-secondary)' }}>
                          Código: {ver.version_code}
                        </span>
                      </div>
                      <span style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>
                        Fecha: {new Date(ver.created_at).toLocaleString()}
                      </span>
                    </div>

                    <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                      <button
                        onClick={() => !ver.activo && handleToggleActivo(ver.id)}
                        disabled={ver.activo}
                        style={{
                          background: 'none',
                          border: 'none',
                          cursor: ver.activo ? 'default' : 'pointer',
                          display: 'flex',
                          alignItems: 'center',
                          gap: '0.25rem',
                          fontSize: '0.75rem',
                          color: ver.activo ? 'var(--accent-cyan)' : 'var(--text-muted)',
                        }}
                        title={ver.activo ? 'Versión activa en producción' : 'Marcar esta versión como la activa'}
                      >
                        {ver.activo ? <CheckCircle2 size={16} /> : <XCircle size={16} />}
                        <span>{ver.activo ? 'Activo' : 'Inactivo'}</span>
                      </button>

                      <button
                        onClick={() => handleDelete(ver.id)}
                        style={{
                          background: 'none',
                          border: 'none',
                          cursor: 'pointer',
                          color: '#f87171',
                          padding: '0.25rem',
                          display: 'flex',
                          alignItems: 'center',
                        }}
                        title="Eliminar esta versión"
                      >
                        <Trash2 size={15} />
                      </button>
                    </div>
                  </div>

                  {ver.description && (
                    <p style={{ color: 'var(--text-secondary)', fontSize: '0.8rem', lineHeight: '1.4', whiteSpace: 'pre-wrap' }}>
                      {ver.description}
                    </p>
                  )}

                  <div style={{ borderTop: '1px solid rgba(255,255,255,0.05)', paddingTop: '0.5rem', marginTop: '0.25rem', display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.7rem' }}>
                    <a
                      href={ver.apk_url}
                      target="_blank"
                      rel="noopener noreferrer"
                      style={{ color: 'var(--accent-cyan)', textDecoration: 'none', fontWeight: 600 }}
                    >
                      Descargar archivo ({ver.apk_filename})
                    </a>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default VersionsManagement;
