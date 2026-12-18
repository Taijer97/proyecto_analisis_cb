import React, { useState, useEffect, useRef } from 'react';
import { 
  Database, 
  UploadCloud, 
  RefreshCw, 
  Trash2, 
  Search, 
  Edit, 
  AlertTriangle, 
  CheckCircle2, 
  Info, 
  ChevronLeft, 
  ChevronRight, 
  X,
  Sparkles,
  Building2,
  FileSpreadsheet,
  Printer
} from 'lucide-react';
import { nocWebSocket } from '../../services/websocket';
import ReporteBajasModal from './ReporteBajasModal';
import type { BajaUgel } from './ReporteBajasModal';
import '../../App.css';

interface DataUgelRecord {
  id: number;
  ii_ee: string | null;
  codmod: string | null;
  cargo: string | null;
  paterno: string | null;
  materno: string | null;
  nombres: string | null;
  dni: string;
  bruto: number | null;
  dscto: number | null;
  liquidez: number | null;
  saldo_disponible: number | null;
  convenio: string | null;
  nivel_magisterial: string | null;
  horas: number | null;
  tipser: string | null;
  fecha_inicio: string | null;
  fecha_termino: string | null;
  ley_permanente: string | null;
  nacimiento: string | null;
  created_at: string;
}

interface Stats {
  total: number;
  nombrados: number;
  contratados: number;
  avg_liquidez: number;
  convenios_count: number;
}



const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

export const DataUgelManagement: React.FC = () => {
  // Data states
  const [records, setRecords] = useState<DataUgelRecord[]>([]);
  const [stats, setStats] = useState<Stats>({
    total: 0,
    nombrados: 0,
    contratados: 0,
    avg_liquidez: 0.0,
    convenios_count: 0
  });
  
  // Pagination & Filters
  const [searchQuery, setSearchQuery] = useState('');
  const [tipserFilter, setTipserFilter] = useState('');
  const [currentPage, setCurrentPage] = useState(1);
  const [totalRecords, setTotalRecords] = useState(0);
  const itemsPerPage = 15;

  // Sedes list loaded dynamically
  const [sedes, setSedes] = useState<{ id: number; nombre: string; etiqueta: string }[]>([]);
  const [selectedConvenio, setSelectedConvenio] = useState('');

  // Upload state
  const [isUploading, setIsUploading] = useState(false);
  const [uploadMessage, setUploadMessage] = useState<{ text: string; type: 'success' | 'error' | 'info' } | null>(null);
  const fileInputRef = useRef<HTMLInputElement>(null);

  // Validation state
  const [validationReport, setValidationReport] = useState<any | null>(null);
  const [selectedFile, setSelectedFile] = useState<File | null>(null);
  const [isValidating, setIsValidating] = useState(false);
  const [uploadProgress, setUploadProgress] = useState<{ progress: number; processed: number; total: number; message: string } | null>(null);
  // Upload result detail
  const [uploadResult, setUploadResult] = useState<{ nuevos: number; actualizados: number; eliminados: number } | null>(null);
  // Reporte de bajas: docentes que salen de la nómina (antes de confirmar o ya eliminados)
  const [reporteBajas, setReporteBajas] = useState<{ bajas: BajaUgel[]; modo: 'previa' | 'aplicada'; convenio: string; archivo: string | null } | null>(null);
  const [bajasAplicadas, setBajasAplicadas] = useState<{ bajas: BajaUgel[]; convenio: string; archivo: string | null } | null>(null);

  // Modals state
  const [editingRecord, setEditingRecord] = useState<DataUgelRecord | null>(null);
  const [isEditing, setIsEditing] = useState(false);
  const [isDeletingAll, setIsDeletingAll] = useState(false);
  const [deleteConfirmText, setDeleteConfirmText] = useState('');

  // Form inputs for editing
  const [editForm, setEditForm] = useState<Partial<DataUgelRecord>>({});

  // 1. Load initial data (una sola vez)
  useEffect(() => {
    fetchSedes();
    fetchStats();

    // Connect WS if not connected
    nocWebSocket.connect();

    const handleUploadProgress = (data: any) => {
      if (data) {
        setUploadProgress(data);
      }
    };

    nocWebSocket.registerListener('ugel_upload_progress', handleUploadProgress);

    return () => {
      nocWebSocket.unregisterListener('ugel_upload_progress', handleUploadProgress);
    };
  }, []);

  // Registros de la página actual: se recargan al cambiar de página, búsqueda o filtro.
  // (Antes siempre pedía la página 1, por eso los botones de paginación no hacían nada.)
  useEffect(() => {
    fetchRecords(currentPage);
  }, [currentPage, searchQuery, tipserFilter]);

  // Evita que una respuesta lenta de una consulta anterior pise la más reciente
  const ultimaConsultaRef = useRef(0);

  const fetchSedes = async () => {
    try {
      const res = await fetch(`${API_BASE_URL}/sedes`);
      if (res.ok) {
        const data = await res.json();
        setSedes(data);
        // Set first sede as default only if not already set
        if (data.length > 0 && !selectedConvenio) {
          setSelectedConvenio(data[0].etiqueta);
        }
      }
    } catch (e) {
      console.error('Error cargando sedes:', e);
    }
  };

  const fetchStats = async () => {
    try {
      const res = await fetch(`${API_BASE_URL}/data-ugel/stats`);
      if (res.ok) {
        const data = await res.json();
        setStats(data);
      }
    } catch (e) {
      console.error('Error cargando estadísticas:', e);
    }
  };

  const fetchRecords = async (page: number) => {
    const consultaId = ++ultimaConsultaRef.current;
    try {
      const offset = (page - 1) * itemsPerPage;
      let url = `${API_BASE_URL}/data-ugel?limit=${itemsPerPage}&offset=${offset}`;
      let countUrl = `${API_BASE_URL}/data-ugel/count`;
      
      const params = [];
      if (searchQuery.trim()) params.push(`q=${encodeURIComponent(searchQuery.trim())}`);
      if (tipserFilter) params.push(`tipser=${encodeURIComponent(tipserFilter)}`);
      
      if (params.length > 0) {
        const paramStr = params.join('&');
        url += `&${paramStr}`;
        countUrl += `?${paramStr}`;
      }

      // Fetch count
      const countRes = await fetch(countUrl);
      if (countRes.ok) {
        const countData = await countRes.json();
        if (consultaId !== ultimaConsultaRef.current) return;
        setTotalRecords(countData.total);
      }

      // Fetch records
      const res = await fetch(url);
      if (res.ok) {
        const data = await res.json();
        if (consultaId !== ultimaConsultaRef.current) return;
        setRecords(data);
      }
    } catch (e) {
      console.error('Error cargando registros de plaza:', e);
    }
  };



  // 3. File Selection and Validation handler
  const handleFileSelect = async (event: React.ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    if (!file) return;

    if (!selectedConvenio) {
      setUploadMessage({ text: 'Debes seleccionar una UGEL antes de cargar el archivo.', type: 'error' });
      if (fileInputRef.current) fileInputRef.current.value = '';
      return;
    }

    setUploadMessage(null);
    setValidationReport(null);
    setUploadResult(null);
    setSelectedFile(file);
    setIsValidating(true);

    const formData = new FormData();
    formData.append('file', file);
    formData.append('convenio', selectedConvenio);

    try {
      const res = await fetch(`${API_BASE_URL}/data-ugel/validate`, {
        method: 'POST',
        body: formData
      });

      const data = await res.json();
      if (res.ok) {
        setValidationReport(data);
      } else {
        setUploadMessage({ 
          text: data.detail || 'Error al validar la estructura del archivo CSV.', 
          type: 'error' 
        });
      }
    } catch (e) {
      setUploadMessage({ text: 'Error de conexión al validar el archivo.', type: 'error' });
    } finally {
      setIsValidating(false);
      if (fileInputRef.current) {
        fileInputRef.current.value = '';
      }
    }
  };

  // Confirm and Execute Carga handler
  const handleConfirmUpload = async () => {
    if (!selectedFile) return;

    setIsUploading(true);
    setUploadProgress(null);
    setUploadResult(null);
    setUploadMessage({ text: `Sincronizando plazas de ${selectedConvenio}...`, type: 'info' });

    const formData = new FormData();
    formData.append('file', selectedFile);
    formData.append('convenio', selectedConvenio);

    try {
      // La carga corre en segundo plano en el servidor: se envía el archivo, se recibe un job_id
      // y se consulta el estado hasta que termine (evita el 504 del proxy en cargas grandes).
      const res = await fetch(`${API_BASE_URL}/data-ugel/upload`, {
        method: 'POST',
        body: formData
      });
      const inicio = await res.json().catch(() => ({}));
      if (!res.ok || !inicio.job_id) {
        setUploadMessage({ text: inicio.detail || 'No se pudo iniciar la carga del archivo.', type: 'error' });
        return;
      }

      let data: any = null;
      let fallosSeguidos = 0;
      while (true) {
        await new Promise((r) => setTimeout(r, 2000));
        try {
          const resEstado = await fetch(`${API_BASE_URL}/data-ugel/upload/${inicio.job_id}`);
          const estado = await resEstado.json().catch(() => ({}));
          if (resEstado.status === 404) {
            setUploadMessage({ text: estado.detail || 'Se perdió el seguimiento de la carga. Revisa los registros antes de volver a subir.', type: 'error' });
            return;
          }
          if (!resEstado.ok) throw new Error(estado.detail || `HTTP ${resEstado.status}`);
          fallosSeguidos = 0;
          if (estado.status === 'completed') { data = estado.result; break; }
          if (estado.status === 'failed') {
            setUploadMessage({ text: estado.error || 'Error al guardar los registros.', type: 'error' });
            return;
          }
        } catch {
          // Cortes momentáneos de red/proxy: se reintenta; tras ~1 minuto se avisa
          fallosSeguidos += 1;
          if (fallosSeguidos >= 30) {
            setUploadMessage({ text: 'Se perdió la conexión mientras se procesaba la carga. Puede haber terminado: revisa los registros.', type: 'error' });
            return;
          }
        }
      }

      if (data && data.success) {
        const nuevos = data.nuevos ?? 0;
        const actualizados = data.actualizados ?? 0;
        const eliminados = data.eliminados ?? 0;
        setUploadResult({ nuevos, actualizados, eliminados });
        const detalle: BajaUgel[] = Array.isArray(data.eliminados_detalle) ? data.eliminados_detalle : [];
        setBajasAplicadas(detalle.length > 0 ? { bajas: detalle, convenio: selectedConvenio, archivo: selectedFile?.name ?? null } : null);
        setUploadMessage({ 
          text: `¡Sincronización de ${selectedConvenio} completada!`, 
          type: 'success' 
        });
        setValidationReport(null);
        setSelectedFile(null);
        fetchStats();
        fetchRecords(1);
        setCurrentPage(1);
      } else {
        setUploadMessage({ text: data.detail || 'Error al guardar los registros.', type: 'error' });
      }
    } catch (e) {
      setUploadMessage({ text: 'Error de conexión al subir el archivo.', type: 'error' });
    } finally {
      setIsUploading(false);
      setUploadProgress(null);
    }
  };

  // Cancel Carga handler
  const handleCancelUpload = () => {
    setValidationReport(null);
    setSelectedFile(null);
    setUploadMessage(null);
    setUploadResult(null);
  };



  // 5. CRUD: Edit record
  const handleOpenEdit = (rec: DataUgelRecord) => {
    setEditingRecord(rec);
    setEditForm(rec);
    setIsEditing(true);
  };

  const handleSaveEdit = async () => {
    if (!editingRecord) return;
    try {
      const res = await fetch(`${API_BASE_URL}/data-ugel/${editingRecord.id}`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(editForm)
      });

      if (res.ok) {
        setIsEditing(false);
        setEditingRecord(null);
        fetchStats();
        fetchRecords(currentPage);
      } else {
        const data = await res.json();
        alert(`Error al guardar: ${data.detail || 'Error interno'}`);
      }
    } catch (e) {
      alert('Error de conexión al guardar.');
    }
  };

  // 6. CRUD: Clear Table
  const handleClearDatabase = async () => {
    if (deleteConfirmText !== 'VACIAR') return;
    try {
      const res = await fetch(`${API_BASE_URL}/data-ugel`, {
        method: 'DELETE'
      });

      if (res.ok) {
        setIsDeletingAll(false);
        setDeleteConfirmText('');
        fetchStats();
        fetchRecords(1);
        setCurrentPage(1);
      } else {
        alert('Error al vaciar la base de datos.');
      }
    } catch (e) {
      alert('Error de conexión.');
    }
  };

  const totalPages = Math.ceil(totalRecords / itemsPerPage) || 1;

  return (
    <div style={{ padding: '1.5rem', display: 'flex', flexDirection: 'column', gap: '1.5rem', width: '100%', minHeight: '100vh', backgroundColor: 'var(--bg-primary)' }}>
      
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '1rem', borderBottom: '1px solid var(--border-color)', paddingBottom: '1rem' }}>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
            <Database size={24} style={{ color: 'var(--accent-cyan)' }} />
            <h1 style={{ fontSize: '1.8rem', fontWeight: 700, background: 'linear-gradient(90deg, #fff 0%, #a5b4fc 100%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
              Base de Plazas UGEL
            </h1>
          </div>
          <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem', marginTop: '0.2rem' }}>
            Carga de archivos de sueldos consolidados, actualización manual de liquidez y sincronización automática de créditos.
          </p>
        </div>
      </div>

      {/* KPI Cards Grid */}
      <div className="dashboard-grid">
        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(6, 182, 212, 0.1)', color: 'var(--accent-cyan)' }}>
            <Database size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>TOTAL PLAZAS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{stats.total.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(16, 185, 129, 0.1)', color: 'var(--color-online)' }}>
            <Sparkles size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>NOMBRADOS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{stats.nombrados.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(245, 158, 11, 0.1)', color: 'var(--color-waiting)' }}>
            <Building2 size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>CONTRATADOS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{stats.contratados.toLocaleString()}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(139, 92, 246, 0.1)', color: 'var(--accent-purple)' }}>
            <FileSpreadsheet size={20} />
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>CONVENIOS</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>{stats.convenios_count}</div>
          </div>
        </div>

        <div className="glass-card" style={{ display: 'flex', alignItems: 'center', gap: '1rem' }}>
          <div style={{ padding: '0.75rem', borderRadius: 'var(--border-radius-sm)', background: 'rgba(239, 68, 68, 0.1)', color: 'var(--color-offline)' }}>
            <div style={{ fontSize: '0.85rem', fontWeight: 700, color: 'var(--color-offline)' }}>S/.</div>
          </div>
          <div>
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>PROM. LIQUIDEZ</div>
            <div style={{ fontSize: '1.4rem', fontWeight: 700 }}>S/. {stats.avg_liquidez.toFixed(2)}</div>
          </div>
        </div>
      </div>

      {/* Main Operations Split */}
      <div style={{ display: 'grid', gridTemplateColumns: '1.3fr 1.7fr', gap: '1.5rem', alignItems: 'start' }}>
        
        {/* Left Side: Upload & Cloud Sync Controls */}
        <div style={{ display: 'flex', flexDirection: 'column', gap: '1.5rem' }}>
          
          {/* CSV File Upload Panel / Validation Report */}
          <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>
            <h2 style={{ fontSize: '1.1rem', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
              <UploadCloud size={18} style={{ color: 'var(--accent-cyan)' }} />
              Cargar Base UGEL (CSV)
            </h2>

            {!validationReport && !isValidating && (
              <>
                <p style={{ color: 'var(--text-secondary)', fontSize: '0.8rem' }}>
                  Selecciona la UGEL destino y sube el CSV de remuneraciones (<strong>punto y coma ;</strong>).
                  Se aplicará sincronización completa: actualiza existentes, agrega nuevos y elimina los que ya no estén en la nómina.
                </p>

                {/* UGEL Selector */}
                <div style={{ display: 'flex', flexDirection: 'column', gap: '0.4rem' }}>
                  <label style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)', display: 'flex', alignItems: 'center', gap: '0.4rem' }}>
                    <Building2 size={12} style={{ color: 'var(--accent-cyan)' }} />
                    UGEL Destino <span style={{ color: '#ef4444' }}>*</span>
                  </label>
                  <select
                    value={selectedConvenio}
                    onChange={(e) => setSelectedConvenio(e.target.value)}
                    style={{
                      width: '100%',
                      padding: '0.65rem 0.75rem',
                      backgroundColor: 'var(--bg-primary)',
                      border: `1px solid ${selectedConvenio ? 'var(--accent-cyan)' : 'rgba(239,68,68,0.5)'}`,
                      borderRadius: 'var(--border-radius-sm)',
                      color: selectedConvenio ? '#fff' : 'var(--text-muted)',
                      outline: 'none',
                      fontSize: '0.9rem',
                      fontWeight: 600,
                      cursor: 'pointer',
                      transition: 'border-color 0.2s'
                    }}
                  >
                    <option value="">— Seleccionar UGEL —</option>
                    {sedes.map(s => (
                      <option key={s.id} value={s.etiqueta}>{s.etiqueta} — {s.nombre}</option>
                    ))}
                  </select>
                  {selectedConvenio && (
                    <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', display: 'flex', alignItems: 'center', gap: '0.25rem' }}>
                      <CheckCircle2 size={10} style={{ color: 'var(--color-online)' }} />
                      Los datos se sincronizarán contra la nómina actual de <strong style={{ color: 'var(--text-primary)' }}>{selectedConvenio}</strong>
                    </div>
                  )}
                </div>

                <input 
                  type="file" 
                  ref={fileInputRef} 
                  onChange={handleFileSelect} 
                  accept=".csv" 
                  onClick={(e) => e.stopPropagation()}
                  style={{ display: 'none' }} 
                />

                <div 
                  onClick={() => selectedConvenio ? fileInputRef.current?.click() : setUploadMessage({ text: 'Selecciona una UGEL primero.', type: 'error' })}
                  style={{
                    border: `2px dashed ${selectedConvenio ? 'var(--border-color)' : 'rgba(239,68,68,0.3)'}`,
                    borderRadius: 'var(--border-radius-sm)',
                    padding: '1.75rem 1.5rem',
                    textAlign: 'center',
                    cursor: selectedConvenio ? 'pointer' : 'not-allowed',
                    backgroundColor: selectedConvenio ? 'rgba(255,255,255,0.01)' : 'rgba(239,68,68,0.03)',
                    transition: 'var(--transition-fast)',
                    opacity: selectedConvenio ? 1 : 0.6
                  }}
                  onMouseEnter={(e) => { if (selectedConvenio) e.currentTarget.style.borderColor = 'var(--accent-cyan)'; }}
                  onMouseLeave={(e) => { if (selectedConvenio) e.currentTarget.style.borderColor = 'var(--border-color)'; }}
                >
                  <UploadCloud size={28} style={{ color: selectedConvenio ? 'var(--text-muted)' : 'rgba(239,68,68,0.4)', marginBottom: '0.4rem' }} />
                  <div style={{ fontSize: '0.85rem', fontWeight: 600 }}>
                    {selectedConvenio ? 'Selecciona el CSV de nómina' : 'Primero selecciona la UGEL'}
                  </div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: '0.2rem' }}>IIEE;CODMOD;CARGO;DNI;BRUTO;LIQUIDEZ;CONVENIO...</div>
                </div>
              </>
            )}

            {isValidating && (
              <div style={{ padding: '2rem', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: '0.75rem' }}>
                <RefreshCw size={32} className="spin" style={{ color: 'var(--accent-cyan)' }} />
                <div style={{ fontSize: '0.85rem', fontWeight: 600 }}>Evaluando estructura del archivo...</div>
                <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Mapeando columnas y validando tipos de datos</div>
              </div>
            )}

            {validationReport && (
              <div style={{ display: 'flex', flexDirection: 'column', gap: '1rem' }}>

                {/* UGEL Convenio Tag */}
                <div style={{
                  display: 'flex', alignItems: 'center', gap: '0.5rem',
                  padding: '0.5rem 0.75rem',
                  backgroundColor: 'rgba(99,102,241,0.1)',
                  border: '1px solid rgba(99,102,241,0.3)',
                  borderRadius: 'var(--border-radius-sm)'
                }}>
                  <Building2 size={14} style={{ color: '#818cf8' }} />
                  <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>Sincronizando para:</span>
                  <strong style={{ fontSize: '0.85rem', color: '#a5b4fc' }}>{selectedConvenio}</strong>
                  {validationReport.current_db_count !== undefined && (
                    <span style={{ marginLeft: 'auto', fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                      {validationReport.current_db_count} registros actuales en DB
                    </span>
                  )}
                </div>

                {/* Status Box */}
                <div style={{
                  padding: '1rem',
                  borderRadius: 'var(--border-radius-sm)',
                  backgroundColor: validationReport.success ? 'rgba(16, 185, 129, 0.08)' : 'rgba(239, 68, 68, 0.08)',
                  border: `1px solid ${validationReport.success ? 'var(--color-online)' : 'var(--color-offline)'}`,
                  display: 'flex',
                  gap: '0.75rem',
                  alignItems: 'flex-start'
                }}>
                  <div style={{ marginTop: '0.1rem' }}>
                    {validationReport.success ? (
                      <CheckCircle2 size={20} style={{ color: 'var(--color-online)' }} />
                    ) : (
                      <AlertTriangle size={20} style={{ color: 'var(--color-offline)' }} />
                    )}
                  </div>
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                    <div style={{ fontSize: '0.9rem', fontWeight: 700, color: validationReport.success ? 'var(--color-online)' : '#f87171' }}>
                      {validationReport.success ? 'Estructura Válida — Listo para sincronizar' : 'Error de Validación'}
                    </div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                      Archivo: <strong>{validationReport.filename}</strong>
                    </div>
                    {validationReport.success ? (
                      <div style={{ fontSize: '0.75rem', color: 'var(--text-primary)', marginTop: '0.2rem' }}>
                        Filas encontradas: <strong>{validationReport.total_rows}</strong> | 
                        Válidas: <strong style={{ color: 'var(--color-online)' }}>{validationReport.valid_rows}</strong>
                        {validationReport.invalid_rows > 0 && (
                          <> | Omitidas: <strong style={{ color: 'var(--color-waiting)' }}>{validationReport.invalid_rows}</strong></>
                        )}
                      </div>
                    ) : (
                      <div style={{ fontSize: '0.75rem', color: '#fca5a5', marginTop: '0.2rem' }}>
                        {validationReport.error}
                      </div>
                    )}
                  </div>
                </div>

                {/* Full-sync impact summary */}
                {validationReport.success && (
                  <div style={{
                    display: 'grid',
                    gridTemplateColumns: '1fr 1fr 1fr',
                    gap: '0.5rem'
                  }}>
                    <div style={{
                      padding: '0.6rem',
                      backgroundColor: 'rgba(16,185,129,0.06)',
                      border: '1px solid rgba(16,185,129,0.2)',
                      borderRadius: 'var(--border-radius-sm)',
                      textAlign: 'center'
                    }}>
                      <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)', marginBottom: '0.2rem' }}>NUEVOS</div>
                      <div style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--color-online)' }}>
                        ~{Math.max(0, (validationReport.valid_rows || 0) - (validationReport.current_db_count || 0))}
                      </div>
                    </div>
                    <div style={{
                      padding: '0.6rem',
                      backgroundColor: 'rgba(6,182,212,0.06)',
                      border: '1px solid rgba(6,182,212,0.2)',
                      borderRadius: 'var(--border-radius-sm)',
                      textAlign: 'center'
                    }}>
                      <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)', marginBottom: '0.2rem' }}>ACTUALIZADOS</div>
                      <div style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--accent-cyan)' }}>
                        ~{Math.min(validationReport.valid_rows || 0, validationReport.current_db_count || 0)}
                      </div>
                    </div>
                    <div style={{
                      padding: '0.6rem',
                      backgroundColor: (validationReport.to_delete_estimate || 0) > 0 ? 'rgba(239,68,68,0.08)' : 'rgba(255,255,255,0.03)',
                      border: `1px solid ${(validationReport.to_delete_estimate || 0) > 0 ? 'rgba(239,68,68,0.3)' : 'var(--border-color)'}`,
                      borderRadius: 'var(--border-radius-sm)',
                      textAlign: 'center'
                    }}>
                      <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)', marginBottom: '0.2rem' }}>ELIMINAR</div>
                      <div style={{ fontSize: '1.1rem', fontWeight: 700, color: (validationReport.to_delete_estimate || 0) > 0 ? '#f87171' : 'var(--text-muted)' }}>
                        {validationReport.to_delete_estimate ?? '—'}
                      </div>
                    </div>
                  </div>
                )}

                {/* Delete warning */}
                {validationReport.success && (validationReport.to_delete_estimate || 0) > 0 && (
                  <div style={{
                    display: 'flex', gap: '0.6rem', alignItems: 'flex-start',
                    padding: '0.75rem',
                    backgroundColor: 'rgba(239,68,68,0.06)',
                    border: '1px solid rgba(239,68,68,0.25)',
                    borderRadius: 'var(--border-radius-sm)'
                  }}>
                    <AlertTriangle size={14} style={{ color: '#f87171', marginTop: '0.1rem', flexShrink: 0 }} />
                    <div style={{ fontSize: '0.75rem', color: '#fca5a5', lineHeight: 1.5 }}>
                      <strong>{validationReport.to_delete_estimate} docente(s)</strong> de <strong>{selectedConvenio}</strong> que están en la base de datos
                      actual <strong>no aparecen en este archivo CSV</strong> y serán eliminados al confirmar.
                      Esto garantiza que la DB refleje exactamente la nómina actual.
                      {Array.isArray(validationReport.to_delete) && validationReport.to_delete.length > 0 && (
                        <div style={{ marginTop: '0.5rem', display: 'flex', gap: '0.75rem', alignItems: 'center', flexWrap: 'wrap' }}>
                          <button
                            type="button"
                            onClick={() => setReporteBajas({ bajas: validationReport.to_delete, modo: 'previa', convenio: selectedConvenio, archivo: selectedFile?.name ?? null })}
                            style={{ display: 'inline-flex', alignItems: 'center', gap: '0.35rem', padding: '0.4rem 0.8rem', borderRadius: '6px', border: '1px solid rgba(239,68,68,0.4)', background: 'rgba(239,68,68,0.12)', color: '#fca5a5', fontSize: '0.75rem', fontWeight: 700, cursor: 'pointer' }}
                          >
                            <Printer size={13} /> Ver / imprimir reporte de bajas
                          </button>
                          {(() => {
                            const n = (validationReport.to_delete as BajaUgel[]).filter((b) => b.creditos_vigentes > 0).length;
                            return n > 0 ? <span><strong>{n}</strong> con crédito vigente.</span> : null;
                          })()}
                        </div>
                      )}
                    </div>
                  </div>
                )}

                {/* Column Mappings Accordion */}
                <div className="glass-card" style={{ padding: '0.75rem', background: 'rgba(255,255,255,0.01)', border: '1px solid var(--border-color)' }}>
                  <details>
                    <summary style={{ cursor: 'pointer', fontSize: '0.8rem', fontWeight: 600, color: 'var(--text-primary)', userSelect: 'none' }}>
                      Mapeo de Columnas ({Object.values(validationReport.columns).filter((c: any) => c.found).length} / {Object.keys(validationReport.columns).length})
                    </summary>
                    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0.5rem', marginTop: '0.75rem', maxHeight: '180px', overflowY: 'auto', paddingRight: '0.25rem' }}>
                      {Object.keys(validationReport.columns).map((key) => {
                        const col = validationReport.columns[key];
                        return (
                          <div key={key} style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0.25rem 0.4rem', backgroundColor: 'var(--bg-primary)', borderRadius: '4px', border: '1px solid var(--border-color)' }}>
                            <span style={{ fontSize: '0.7rem', fontWeight: 500, fontFamily: 'var(--font-mono)' }}>{col.expected}</span>
                            {col.found ? (
                              <span style={{ fontSize: '0.65rem', color: 'var(--color-online)', display: 'flex', alignItems: 'center', gap: '0.1rem' }}>
                                <CheckCircle2 size={10} /> Mapeado ({col.csv_header})
                              </span>
                            ) : (
                              <span style={{ fontSize: '0.65rem', color: 'var(--color-waiting)', display: 'flex', alignItems: 'center', gap: '0.1rem' }}>
                                <AlertTriangle size={10} /> Vacío
                              </span>
                            )}
                          </div>
                        );
                      })}
                    </div>
                  </details>
                </div>

                {/* Format Warnings */}
                {validationReport.warnings && validationReport.warnings.length > 0 && (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                    <div style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--color-waiting)', display: 'flex', alignItems: 'center', gap: '0.25rem' }}>
                      <AlertTriangle size={12} />
                      Advertencias de Formato ({validationReport.warnings.length})
                    </div>
                    <div style={{
                      backgroundColor: 'rgba(0,0,0,0.4)',
                      border: '1px solid rgba(245, 158, 11, 0.2)',
                      borderRadius: 'var(--border-radius-sm)',
                      padding: '0.5rem',
                      maxHeight: '100px',
                      overflowY: 'auto',
                      fontFamily: 'var(--font-mono)',
                      fontSize: '0.65rem',
                      color: 'var(--color-waiting)',
                      lineHeight: '1.2'
                    }}>
                      {validationReport.warnings.map((warn: string, wIdx: number) => (
                        <div key={wIdx} style={{ marginBottom: '0.2rem' }}>• {warn}</div>
                      ))}
                    </div>
                  </div>
                )}

                {/* Preview Table */}
                {validationReport.preview && validationReport.preview.length > 0 && (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                    <div style={{ fontSize: '0.75rem', fontWeight: 600, color: 'var(--text-secondary)' }}>Vista Previa de Plazas:</div>
                    <div style={{ overflowX: 'auto', border: '1px solid var(--border-color)', borderRadius: '4px' }}>
                      <table style={{ margin: 0, width: '100%', fontSize: '0.7rem' }}>
                        <thead>
                          <tr style={{ backgroundColor: 'var(--bg-primary)' }}>
                            <th style={{ padding: '0.4rem' }}>DNI</th>
                            <th style={{ padding: '0.4rem' }}>Docente</th>
                            <th style={{ padding: '0.4rem' }}>Liquidez</th>
                          </tr>
                        </thead>
                        <tbody>
                          {validationReport.preview.map((row: any, rIdx: number) => (
                            <tr key={rIdx}>
                              <td style={{ padding: '0.4rem', fontFamily: 'var(--font-mono)' }}>{row.dni}</td>
                              <td style={{ padding: '0.4rem', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', maxWidth: '120px' }}>
                                {row.paterno} {row.materno}, {row.nombres}
                              </td>
                              <td style={{ padding: '0.4rem', fontWeight: 'bold', color: 'var(--color-online)' }}>
                                S/. {row.liquidez !== null ? row.liquidez.toFixed(2) : '—'}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                )}

                {/* Execution controls / Progress bar */}
                {isUploading ? (
                  <div style={{ display: 'flex', flexDirection: 'column', gap: '0.5rem', marginTop: '0.5rem' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
                      <span>{uploadProgress ? uploadProgress.message : 'Guardando plazas en base de datos...'}</span>
                      <span style={{ fontWeight: 'bold', color: 'var(--accent-cyan)' }}>
                        {uploadProgress ? `${Math.round(uploadProgress.progress * 100)}%` : '...'}
                      </span>
                    </div>
                    {/* Progress track */}
                    <div style={{
                      height: '8px',
                      backgroundColor: 'rgba(255, 255, 255, 0.05)',
                      borderRadius: '4px',
                      overflow: 'hidden',
                      border: '1px solid var(--border-color)',
                      position: 'relative'
                    }}>
                      {/* Progress fill */}
                      <div style={{
                        width: uploadProgress ? `${uploadProgress.progress * 100}%` : '0%',
                        height: '100%',
                        background: 'linear-gradient(90deg, var(--accent-cyan) 0%, #10B981 100%)',
                        transition: 'width 0.3s ease-out',
                        boxShadow: '0 0 10px rgba(6, 182, 212, 0.5)'
                      }} />
                    </div>
                    {uploadProgress && (
                      <div style={{ fontSize: '0.65rem', color: 'var(--text-muted)', textAlign: 'right' }}>
                        Procesado: {uploadProgress.processed} / {uploadProgress.total} plazas
                      </div>
                    )}
                  </div>
                ) : (
                  <div style={{ display: 'flex', gap: '0.5rem', marginTop: '0.5rem' }}>
                    <button 
                      onClick={handleCancelUpload}
                      style={{
                        flex: 1,
                        padding: '0.6rem',
                        backgroundColor: 'transparent',
                        border: '1px solid var(--border-color)',
                        borderRadius: 'var(--border-radius-sm)',
                        color: '#fff',
                        fontSize: '0.8rem',
                        fontWeight: 600,
                        cursor: 'pointer'
                      }}
                    >
                      Cancelar
                    </button>
                    <button 
                      onClick={handleConfirmUpload}
                      disabled={!validationReport.success || isUploading}
                      style={{
                        flex: 2,
                        padding: '0.6rem',
                        backgroundColor: validationReport.success ? 'var(--accent-cyan)' : 'var(--text-muted)',
                        border: 'none',
                        borderRadius: 'var(--border-radius-sm)',
                        color: '#0b0f19',
                        fontSize: '0.8rem',
                        fontWeight: 700,
                        cursor: validationReport.success ? 'pointer' : 'not-allowed',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'center',
                        gap: '0.5rem'
                      }}
                    >
                      <CheckCircle2 size={14} />
                      Confirmar Carga
                    </button>
                  </div>
                )}

              </div>
            )}

            {uploadMessage && (
              <div style={{
                padding: '0.75rem 1rem',
                borderRadius: 'var(--border-radius-sm)',
                backgroundColor: uploadMessage.type === 'success' ? 'rgba(16, 185, 129, 0.08)' : uploadMessage.type === 'error' ? 'rgba(239, 68, 68, 0.08)' : 'rgba(6, 182, 212, 0.08)',
                border: `1px solid ${uploadMessage.type === 'success' ? 'var(--color-online)' : uploadMessage.type === 'error' ? 'var(--color-offline)' : 'var(--accent-cyan)'}`,
                color: uploadMessage.type === 'success' ? 'var(--color-online)' : uploadMessage.type === 'error' ? '#fca5a5' : 'var(--text-primary)',
                fontSize: '0.8rem',
                display: 'flex',
                flexDirection: 'column',
                gap: '0.4rem'
              }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                  {uploadMessage.type === 'success' ? <CheckCircle2 size={16} /> : <Info size={16} />}
                  <span style={{ fontWeight: 600 }}>{uploadMessage.text}</span>
                </div>
                {uploadResult && (
                  <div style={{ display: 'flex', gap: '1rem', paddingLeft: '1.3rem', flexWrap: 'wrap' }}>
                    <span style={{ fontSize: '0.75rem', color: 'var(--color-online)' }}>✦ Nuevos: <strong>{uploadResult.nuevos}</strong></span>
                    <span style={{ fontSize: '0.75rem', color: 'var(--accent-cyan)' }}>↻ Actualizados: <strong>{uploadResult.actualizados}</strong></span>
                    <span style={{ fontSize: '0.75rem', color: uploadResult.eliminados > 0 ? '#fca5a5' : 'var(--text-muted)' }}>✕ Eliminados: <strong>{uploadResult.eliminados}</strong></span>
                    {bajasAplicadas && (
                      <button
                        type="button"
                        onClick={() => setReporteBajas({ ...bajasAplicadas, modo: 'aplicada' })}
                        style={{ display: 'inline-flex', alignItems: 'center', gap: '0.3rem', padding: '0.15rem 0.6rem', borderRadius: '6px', border: '1px solid rgba(239,68,68,0.4)', background: 'rgba(239,68,68,0.12)', color: '#fca5a5', fontSize: '0.72rem', fontWeight: 700, cursor: 'pointer' }}
                      >
                        <Printer size={12} /> Reporte de eliminados
                      </button>
                    )}
                  </div>
                )}
              </div>
            )}

            {!validationReport && !isValidating && (
              <button 
                onClick={() => setIsDeletingAll(true)}
                style={{
                  marginTop: '0.5rem',
                  padding: '0.6rem',
                  backgroundColor: 'rgba(239, 68, 68, 0.1)',
                  border: '1px solid rgba(239, 68, 68, 0.2)',
                  borderRadius: 'var(--border-radius-sm)',
                  color: '#f87171',
                  fontSize: '0.8rem',
                  fontWeight: 600,
                  cursor: 'pointer',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  gap: '0.5rem',
                  transition: 'var(--transition-fast)'
                }}
                onMouseEnter={(e) => e.currentTarget.style.backgroundColor = 'rgba(239, 68, 68, 0.2)'}
                onMouseLeave={(e) => e.currentTarget.style.backgroundColor = 'rgba(239, 68, 68, 0.1)'}
              >
                <Trash2 size={14} />
                Vaciar Plazas Locales
              </button>
            )}
          </div>

        </div>

        {/* Right Side: Data Search and Records Table */}
        <div className="glass-card" style={{ display: 'flex', flexDirection: 'column', gap: '1rem', minHeight: '400px' }}>
          
          {/* Filters Bar */}
          <div style={{ display: 'flex', gap: '0.75rem', flexWrap: 'wrap', alignItems: 'center' }}>
            
            {/* Search Box */}
            <div style={{ position: 'relative', flexGrow: 1, minWidth: '200px' }}>
              <Search size={16} style={{ position: 'absolute', left: '0.75rem', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-muted)' }} />
              <input 
                type="text" 
                placeholder="Buscar por DNI, Nombres o I.E..."
                value={searchQuery}
                onChange={(e) => { setSearchQuery(e.target.value); setCurrentPage(1); }}
                style={{
                  width: '100%',
                  padding: '0.6rem 0.6rem 0.6rem 2.2rem',
                  backgroundColor: 'var(--bg-primary)',
                  border: '1px solid var(--border-color)',
                  borderRadius: 'var(--border-radius-sm)',
                  color: '#fff',
                  outline: 'none',
                  fontSize: '0.85rem'
                }}
              />
            </div>

            {/* Tipser Filter */}
            <select 
              value={tipserFilter}
              onChange={(e) => { setTipserFilter(e.target.value); setCurrentPage(1); }}
              style={{
                padding: '0.6rem',
                backgroundColor: 'var(--bg-primary)',
                border: '1px solid var(--border-color)',
                borderRadius: 'var(--border-radius-sm)',
                color: '#fff',
                outline: 'none',
                fontSize: '0.85rem'
              }}
            >
              <option value="">Todos los Servidores</option>
              <option value="DOCENTE NOMBRADO">Docentes Nombrados</option>
              <option value="DOCENTE CONTRATADO">Docentes Contratados</option>
            </select>
          </div>

          {/* Table */}
          <div className="table-container" style={{ maxHeight: '550px', overflowY: 'auto' }}>
            <table>
              <thead>
                <tr>
                  <th>Docente</th>
                  <th>DNI</th>
                  <th>Sueldos</th>
                  <th>Liquidez</th>
                  <th>Convenio</th>
                  <th>Tipo Servidor</th>
                  <th style={{ textAlign: 'center' }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {records.length === 0 ? (
                  <tr>
                    <td colSpan={7} style={{ textAlign: 'center', color: 'var(--text-muted)', padding: '3rem 1rem' }}>
                      <Database size={24} style={{ marginBottom: '0.5rem', opacity: 0.5 }} />
                      <div>No se encontraron plazas cargadas en la base de datos.</div>
                    </td>
                  </tr>
                ) : (
                  records.map(rec => (
                    <tr key={rec.id}>
                      <td>
                        <div style={{ fontWeight: 600 }}>{`${rec.paterno || ''} ${rec.materno || ''}, ${rec.nombres || ''}`}</div>
                        <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>I.E: {rec.ii_ee || '—'} | Plz: {rec.cargo || '—'}</div>
                      </td>
                      <td style={{ fontFamily: 'var(--font-mono)', fontSize: '0.85rem' }}>{rec.dni}</td>
                      <td>
                        <div style={{ fontSize: '0.8rem' }}>Bruto: S/. {(rec.bruto || 0).toFixed(2)}</div>
                        <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>Desc: S/. {(rec.dscto || 0).toFixed(2)}</div>
                      </td>
                      <td style={{ color: (rec.liquidez || 0) > 0 ? 'var(--color-online)' : 'var(--color-offline)', fontWeight: 700 }}>
                        S/. {(rec.liquidez || 0).toFixed(2)}
                      </td>
                      <td>
                        <span style={{ fontSize: '0.75rem', padding: '0.1rem 0.4rem', borderRadius: '4px', backgroundColor: 'rgba(255,255,255,0.05)', color: 'var(--text-secondary)' }}>
                          {rec.convenio || '—'}
                        </span>
                      </td>
                      <td style={{ fontSize: '0.75rem' }}>{rec.tipser || '—'}</td>
                      <td>
                        <div style={{ display: 'flex', justifyContent: 'center' }}>
                          <button 
                            onClick={() => handleOpenEdit(rec)}
                            style={{
                              padding: '0.4rem',
                              backgroundColor: 'rgba(6, 182, 212, 0.1)',
                              border: '1px solid rgba(6, 182, 212, 0.2)',
                              color: 'var(--accent-cyan)',
                              borderRadius: '4px',
                              cursor: 'pointer',
                              display: 'flex',
                              alignItems: 'center'
                            }}
                          >
                            <Edit size={12} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {/* Pagination Controls */}
          {totalRecords > itemsPerPage && (
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: '0.5rem', borderTop: '1px solid var(--border-color)', paddingTop: '1rem' }}>
              <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
                Mostrando {records.length} de {totalRecords} plazas
              </span>
              <div style={{ display: 'flex', gap: '0.5rem' }}>
                <button 
                  onClick={() => setCurrentPage(prev => Math.max(1, prev - 1))}
                  disabled={currentPage === 1}
                  className="glass-card"
                  style={{ padding: '0.4rem 0.8rem', display: 'flex', alignItems: 'center', cursor: 'pointer', opacity: currentPage === 1 ? 0.4 : 1 }}
                >
                  <ChevronLeft size={14} />
                </button>
                <span style={{ padding: '0.4rem 0.8rem', fontSize: '0.85rem', color: 'var(--text-primary)' }}>
                  Página {currentPage} de {totalPages}
                </span>
                <button 
                  onClick={() => setCurrentPage(prev => Math.min(totalPages, prev + 1))}
                  disabled={currentPage === totalPages}
                  className="glass-card"
                  style={{ padding: '0.4rem 0.8rem', display: 'flex', alignItems: 'center', cursor: 'pointer', opacity: currentPage === totalPages ? 0.4 : 1 }}
                >
                  <ChevronRight size={14} />
                </button>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* MODAL 1: Edit Record */}
      {isEditing && (
        <div style={{
          position: 'fixed',
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          backgroundColor: 'rgba(0,0,0,0.8)',
          zIndex: 1000,
          display: 'flex',
          justifyContent: 'center',
          alignItems: 'center',
          padding: '1rem'
        }}>
          <div className="glass-card" style={{
            width: '100%',
            maxWidth: '600px',
            backgroundColor: 'var(--bg-secondary)',
            border: '1px solid var(--border-color)',
            display: 'flex',
            flexDirection: 'column',
            gap: '1rem',
            animation: 'scale-up 0.2s ease'
          }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderBottom: '1px solid var(--border-color)', paddingBottom: '0.75rem' }}>
              <h2 style={{ fontSize: '1.2rem', display: 'flex', alignItems: 'center', gap: '0.5rem' }}>
                <Edit size={18} style={{ color: 'var(--accent-cyan)' }} />
                Editar Plaza UGEL
              </h2>
              <button onClick={() => setIsEditing(false)} style={{ background: 'none', border: 'none', color: 'var(--text-muted)', cursor: 'pointer' }}>
                <X size={18} />
              </button>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '1rem', maxHeight: '400px', overflowY: 'auto', paddingRight: '0.5rem' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Nombres</label>
                <input 
                  type="text" 
                  value={editForm.nombres || ''} 
                  onChange={(e) => setEditForm({ ...editForm, nombres: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Apellido Paterno</label>
                <input 
                  type="text" 
                  value={editForm.paterno || ''} 
                  onChange={(e) => setEditForm({ ...editForm, paterno: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Apellido Materno</label>
                <input 
                  type="text" 
                  value={editForm.materno || ''} 
                  onChange={(e) => setEditForm({ ...editForm, materno: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>DNI</label>
                <input 
                  type="text" 
                  value={editForm.dni || ''} 
                  onChange={(e) => setEditForm({ ...editForm, dni: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Sueldo Bruto (S/.)</label>
                <input 
                  type="number" 
                  value={editForm.bruto || 0} 
                  onChange={(e) => {
                    const brut = parseFloat(e.target.value) || 0;
                    const dsc = editForm.dscto || 0;
                    setEditForm({ ...editForm, bruto: brut, liquidez: brut - dsc });
                  }}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Descuento de Ley (S/.)</label>
                <input 
                  type="number" 
                  value={editForm.dscto || 0} 
                  onChange={(e) => {
                    const dsc = parseFloat(e.target.value) || 0;
                    const brut = editForm.bruto || 0;
                    setEditForm({ ...editForm, dscto: dsc, liquidez: brut - dsc });
                  }}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Liquidez Calculada (S/.)</label>
                <input 
                  type="number" 
                  disabled
                  value={editForm.liquidez || 0} 
                  style={{ padding: '0.5rem', backgroundColor: 'rgba(255,255,255,0.03)', border: '1px solid var(--border-color)', borderRadius: '4px', color: 'var(--color-online)', fontWeight: 'bold' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Saldo Disponible (S/.)</label>
                <input 
                  type="number" 
                  value={editForm.saldo_disponible || 0} 
                  onChange={(e) => setEditForm({ ...editForm, saldo_disponible: parseFloat(e.target.value) || 0 })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Convenio (Etiqueta)</label>
                <input 
                  type="text" 
                  value={editForm.convenio || ''} 
                  onChange={(e) => setEditForm({ ...editForm, convenio: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: '0.25rem' }}>
                <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Tipo de Servidor</label>
                <input 
                  type="text" 
                  value={editForm.tipser || ''} 
                  onChange={(e) => setEditForm({ ...editForm, tipser: e.target.value })}
                  style={{ padding: '0.5rem', backgroundColor: 'var(--bg-primary)', border: '1px solid var(--border-color)', borderRadius: '4px', color: '#fff' }}
                />
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '0.5rem', borderTop: '1px solid var(--border-color)', paddingTop: '0.75rem', marginTop: '0.5rem' }}>
              <button 
                onClick={() => setIsEditing(false)} 
                style={{ padding: '0.5rem 1rem', background: 'none', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', color: '#fff', cursor: 'pointer' }}
              >
                Cancelar
              </button>
              <button 
                onClick={handleSaveEdit}
                style={{ padding: '0.5rem 1rem', backgroundColor: 'var(--accent-cyan)', border: 'none', borderRadius: 'var(--border-radius-sm)', color: '#0b0f19', fontWeight: 'bold', cursor: 'pointer' }}
              >
                Guardar Cambios
              </button>
            </div>
          </div>
        </div>
      )}

      {/* MODAL 2: Double Confirmation for Deleting All */}
      {isDeletingAll && (
        <div style={{
          position: 'fixed',
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          backgroundColor: 'rgba(0,0,0,0.85)',
          zIndex: 1000,
          display: 'flex',
          justifyContent: 'center',
          alignItems: 'center',
          padding: '1rem'
        }}>
          <div className="glass-card" style={{
            width: '100%',
            maxWidth: '450px',
            backgroundColor: 'var(--bg-secondary)',
            border: '1px solid rgba(239, 68, 68, 0.2)',
            display: 'flex',
            flexDirection: 'column',
            gap: '1rem',
            animation: 'scale-up 0.2s ease'
          }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '0.5rem', color: '#ef4444' }}>
              <AlertTriangle size={24} />
              <h2 style={{ fontSize: '1.2rem', color: '#f87171' }}>¿Vaciar Base de Datos?</h2>
            </div>
            
            <p style={{ color: 'var(--text-secondary)', fontSize: '0.85rem' }}>
              Esta acción eliminará por completo todos los registros de plazas locales de UGEL. Esto <strong>no se puede deshacer</strong>.
            </p>

            <div style={{ display: 'flex', flexDirection: 'column', gap: '0.4rem', marginTop: '0.5rem' }}>
              <label style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>Escribe <strong>VACIAR</strong> para confirmar:</label>
              <input 
                type="text" 
                value={deleteConfirmText}
                onChange={(e) => setDeleteConfirmText(e.target.value)}
                placeholder="VACIAR"
                style={{
                  width: '100%',
                  padding: '0.6rem',
                  backgroundColor: 'var(--bg-primary)',
                  border: '1px solid rgba(239, 68, 68, 0.3)',
                  borderRadius: 'var(--border-radius-sm)',
                  color: '#fff',
                  outline: 'none',
                  textAlign: 'center',
                  fontSize: '0.9rem',
                  fontWeight: 'bold',
                  letterSpacing: '0.05em'
                }}
              />
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '0.5rem', marginTop: '0.5rem' }}>
              <button 
                onClick={() => { setIsDeletingAll(false); setDeleteConfirmText(''); }}
                style={{ padding: '0.5rem 1rem', background: 'none', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', color: '#fff', cursor: 'pointer' }}
              >
                Cancelar
              </button>
              <button 
                onClick={handleClearDatabase}
                disabled={deleteConfirmText !== 'VACIAR'}
                style={{
                  padding: '0.5rem 1rem',
                  backgroundColor: deleteConfirmText === 'VACIAR' ? '#ef4444' : 'rgba(239, 68, 68, 0.3)',
                  border: 'none',
                  borderRadius: 'var(--border-radius-sm)',
                  color: deleteConfirmText === 'VACIAR' ? '#fff' : 'var(--text-muted)',
                  fontWeight: 'bold',
                  cursor: deleteConfirmText === 'VACIAR' ? 'pointer' : 'default'
                }}
              >
                Sí, vaciar base de datos
              </button>
            </div>
          </div>
        </div>
      )}

      {reporteBajas && (
        <ReporteBajasModal
          bajas={reporteBajas.bajas}
          convenio={reporteBajas.convenio}
          archivo={reporteBajas.archivo}
          modo={reporteBajas.modo}
          onClose={() => setReporteBajas(null)}
        />
      )}
    </div>
  );
};

export default DataUgelManagement;
