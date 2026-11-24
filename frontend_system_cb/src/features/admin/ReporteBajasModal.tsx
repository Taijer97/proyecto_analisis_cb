import { useEffect, useMemo, useState } from 'react';
import { X, Printer, Download, AlertTriangle, Search } from 'lucide-react';

/** Plaza que deja de figurar en la nómina (docente que ya no trabaja). */
export interface BajaUgel {
  id: number;
  dni: string;
  paterno: string | null;
  materno: string | null;
  nombres: string | null;
  codmod: string | null;
  cargo: string | null;
  ii_ee: string | null;
  tipser: string | null;
  liquidez: number | null;
  fecha_termino: string | null;
  creditos_vigentes: number;
  saldo_pendiente: number;
}

interface Props {
  bajas: BajaUgel[];
  convenio: string;
  archivo?: string | null;
  /** 'previa' = antes de confirmar la carga; 'aplicada' = ya se eliminaron */
  modo: 'previa' | 'aplicada';
  onClose: () => void;
}

const soles = (n: number) => `S/ ${n.toLocaleString('es-PE', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
const nombreCompleto = (b: BajaUgel) => `${b.paterno ?? ''} ${b.materno ?? ''}, ${b.nombres ?? ''}`.replace(/^\s*,\s*/, '').trim();
const esc = (v: unknown) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c] as string));

function titulo(modo: Props['modo']) {
  return modo === 'previa' ? 'Reporte de bajas por aplicar' : 'Reporte de bajas aplicadas';
}

/** Abre una ventana con el reporte en formato de impresión y lanza el diálogo de imprimir. */
function imprimir(bajas: BajaUgel[], convenio: string, archivo: string | null | undefined, modo: Props['modo']) {
  const conCredito = bajas.filter((b) => b.creditos_vigentes > 0);
  const saldoTotal = conCredito.reduce((s, b) => s + b.saldo_pendiente, 0);
  const fecha = new Date().toLocaleString('es-PE', { dateStyle: 'long', timeStyle: 'short' });
  const filas = bajas.map((b, i) => `
    <tr class="${b.creditos_vigentes > 0 ? 'deuda' : ''}">
      <td class="num">${i + 1}</td>
      <td class="mono">${esc(b.dni)}</td>
      <td>${esc(nombreCompleto(b))}</td>
      <td class="mono">${esc(b.codmod)}</td>
      <td>${esc(b.cargo)}</td>
      <td>${esc(b.ii_ee)}</td>
      <td>${esc(b.tipser)}</td>
      <td>${esc(b.fecha_termino ?? '')}</td>
      <td class="num">${b.creditos_vigentes > 0 ? esc(soles(b.saldo_pendiente)) : '—'}</td>
    </tr>`).join('');

  const html = `<!doctype html><html lang="es"><head><meta charset="utf-8">
<title>${esc(titulo(modo))} - ${esc(convenio)}</title>
<style>
  * { box-sizing: border-box; }
  body { font-family: Arial, Helvetica, sans-serif; color: #111; margin: 24px; font-size: 11px; background: #fff; }
  h1 { font-size: 16px; margin: 0 0 4px; }
  .meta { color: #444; margin-bottom: 12px; line-height: 1.5; }
  .resumen { display: flex; gap: 24px; margin: 10px 0 14px; padding: 8px 10px; border: 1px solid #bbb; }
  .resumen b { font-size: 13px; }
  table { width: 100%; border-collapse: collapse; }
  th, td { border: 1px solid #999; padding: 4px 5px; text-align: left; vertical-align: top; }
  th { background: #e8e8e8; font-size: 10px; text-transform: uppercase; }
  tr.deuda td { background: #fde8e8; }
  .num { text-align: right; white-space: nowrap; }
  .mono { font-family: "Courier New", monospace; }
  .nota { margin-top: 10px; color: #444; }
  .firmas { display: flex; justify-content: space-around; margin-top: 60px; }
  .firmas div { border-top: 1px solid #333; width: 220px; text-align: center; padding-top: 4px; }
  thead { display: table-header-group; }
  tr { page-break-inside: avoid; }
  @page { size: A4 landscape; margin: 12mm; }
</style></head><body>
  <h1>Cooperativa CB — ${esc(titulo(modo))}</h1>
  <div class="meta">
    Convenio / UGEL: <b>${esc(convenio)}</b>${archivo ? ` &nbsp;·&nbsp; Archivo: ${esc(archivo)}` : ''}<br>
    Generado: ${esc(fecha)}<br>
    ${modo === 'previa'
      ? 'Docentes que están en la base actual y <b>no figuran en el nuevo archivo</b>: se eliminarán al confirmar la carga (ya no trabajan en el convenio).'
      : 'Docentes que <b>fueron eliminados</b> de la base porque no figuraban en el archivo cargado (ya no trabajan en el convenio).'}
  </div>
  <div class="resumen">
    <span>Total de bajas: <b>${bajas.length}</b></span>
    <span>Con crédito vigente: <b>${conCredito.length}</b></span>
    <span>Saldo pendiente de esos créditos: <b>${esc(soles(saldoTotal))}</b></span>
  </div>
  <table>
    <thead><tr>
      <th>#</th><th>DNI</th><th>Apellidos y nombres</th><th>Cód. modular</th><th>Cargo</th>
      <th>II.EE.</th><th>Tipo serv.</th><th>Fecha término</th><th>Saldo crédito</th>
    </tr></thead>
    <tbody>${filas}</tbody>
  </table>
  <div class="nota">Las filas resaltadas tienen un crédito vigente con la cooperativa: requieren seguimiento de cobranza fuera de planilla.</div>
  <div class="firmas"><div>Elaborado por</div><div>V.° B.° Jefatura</div></div>
  <script>window.onload = function () { window.focus(); window.print(); };</script>
</body></html>`;

  const w = window.open('', '_blank');
  if (!w) {
    alert('El navegador bloqueó la ventana de impresión. Permite las ventanas emergentes para este sitio.');
    return;
  }
  w.document.open();
  w.document.write(html);
  w.document.close();
}

/** Descarga el reporte como CSV (se abre en Excel). */
function descargarCsv(bajas: BajaUgel[], convenio: string, modo: Props['modo']) {
  const cols = ['DNI', 'Apellido paterno', 'Apellido materno', 'Nombres', 'Cod. modular', 'Cargo', 'II.EE.', 'Tipo servicio', 'Fecha termino', 'Liquidez', 'Creditos vigentes', 'Saldo pendiente'];
  const q = (v: unknown) => `"${String(v ?? '').replace(/"/g, '""')}"`;
  const lineas = bajas.map((b) => [
    b.dni, b.paterno, b.materno, b.nombres, b.codmod, b.cargo, b.ii_ee, b.tipser,
    b.fecha_termino ?? '', b.liquidez ?? '', b.creditos_vigentes, b.saldo_pendiente.toFixed(2),
  ].map(q).join(';'));
  const csv = '﻿' + [cols.map(q).join(';'), ...lineas].join('\r\n');
  const url = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8' }));
  const a = document.createElement('a');
  a.href = url;
  a.download = `bajas_${modo}_${convenio}_${new Date().toISOString().slice(0, 10)}.csv`;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}

export const ReporteBajasModal = ({ bajas, convenio, archivo, modo, onClose }: Props) => {
  const [filtro, setFiltro] = useState('');
  const [soloConCredito, setSoloConCredito] = useState(false);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => { if (e.key === 'Escape') onClose(); };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [onClose]);

  const conCredito = bajas.filter((b) => b.creditos_vigentes > 0);
  const saldoTotal = conCredito.reduce((s, b) => s + b.saldo_pendiente, 0);

  const visibles = useMemo(() => {
    const t = filtro.trim().toLowerCase();
    return bajas.filter((b) =>
      (!soloConCredito || b.creditos_vigentes > 0) &&
      (!t || b.dni.includes(t) || nombreCompleto(b).toLowerCase().includes(t) || (b.codmod ?? '').toLowerCase().includes(t) || (b.ii_ee ?? '').toLowerCase().includes(t))
    );
  }, [bajas, filtro, soloConCredito]);

  return (
    <div
      style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.6)', display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 1000, padding: '16px' }}
      onMouseDown={(e) => { if (e.target === e.currentTarget) onClose(); }}
    >
      <div style={{ width: '100%', maxWidth: '1100px', maxHeight: '90vh', display: 'flex', flexDirection: 'column', gap: '0.8rem', background: 'var(--bg-secondary)', border: '1px solid var(--border-color)', borderRadius: 'var(--border-radius-sm)', padding: '1.1rem', color: 'var(--text-primary)' }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: '1rem' }}>
          <div>
            <h2 style={{ fontSize: '1.1rem', fontWeight: 700 }}>{titulo(modo)} — {convenio}</h2>
            <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '0.2rem' }}>
              {modo === 'previa'
                ? 'Docentes de la base actual que no figuran en el nuevo archivo. Se eliminarán al confirmar la carga.'
                : 'Docentes eliminados de la base en esta carga porque ya no figuraban en el archivo.'}
            </p>
          </div>
          <button type="button" onClick={onClose} style={{ background: 'none', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }} aria-label="Cerrar">
            <X size={18} />
          </button>
        </div>

        <div style={{ display: 'flex', gap: '1.2rem', flexWrap: 'wrap', fontSize: '0.8rem' }}>
          <span>Total de bajas: <strong>{bajas.length}</strong></span>
          <span style={{ color: conCredito.length > 0 ? '#fca5a5' : 'var(--text-secondary)' }}>
            Con crédito vigente: <strong>{conCredito.length}</strong>
          </span>
          <span style={{ color: conCredito.length > 0 ? '#fca5a5' : 'var(--text-secondary)' }}>
            Saldo pendiente: <strong>{soles(saldoTotal)}</strong>
          </span>
        </div>

        {conCredito.length > 0 && (
          <div style={{ display: 'flex', gap: '0.5rem', alignItems: 'flex-start', padding: '0.6rem 0.75rem', background: 'rgba(239,68,68,0.06)', border: '1px solid rgba(239,68,68,0.25)', borderRadius: 'var(--border-radius-sm)', fontSize: '0.75rem', color: '#fca5a5' }}>
            <AlertTriangle size={14} style={{ flexShrink: 0, marginTop: '0.1rem' }} />
            {conCredito.length} de estas personas tienen un crédito vigente: dejarán de descontarse por planilla y necesitan seguimiento de cobranza.
          </div>
        )}

        <div style={{ display: 'flex', gap: '0.75rem', flexWrap: 'wrap', alignItems: 'center' }}>
          <div style={{ position: 'relative', flex: 1, minWidth: '220px' }}>
            <Search size={15} style={{ position: 'absolute', left: '0.7rem', top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
            <input
              value={filtro}
              onChange={(e) => setFiltro(e.target.value)}
              placeholder="Buscar por DNI, nombre, código modular o II.EE."
              style={{ width: '100%', padding: '0.55rem 0.7rem 0.55rem 2.1rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'var(--bg-primary)', color: 'var(--text-primary)', fontSize: '0.8rem', outline: 'none', boxSizing: 'border-box' }}
            />
          </div>
          <label style={{ display: 'flex', alignItems: 'center', gap: '0.4rem', fontSize: '0.8rem', cursor: 'pointer' }}>
            <input type="checkbox" checked={soloConCredito} onChange={(e) => setSoloConCredito(e.target.checked)} />
            Solo con crédito vigente
          </label>
          <button
            type="button"
            onClick={() => descargarCsv(bajas, convenio, modo)}
            style={{ display: 'inline-flex', alignItems: 'center', gap: '0.35rem', padding: '0.55rem 0.9rem', borderRadius: 'var(--border-radius-sm)', border: '1px solid var(--border-color)', background: 'transparent', color: 'var(--text-primary)', fontSize: '0.8rem', cursor: 'pointer' }}
          >
            <Download size={14} /> Excel (CSV)
          </button>
          <button
            type="button"
            onClick={() => imprimir(bajas, convenio, archivo, modo)}
            style={{ display: 'inline-flex', alignItems: 'center', gap: '0.35rem', padding: '0.55rem 0.9rem', borderRadius: 'var(--border-radius-sm)', border: 'none', background: 'var(--accent-cyan)', color: '#0b1220', fontWeight: 700, fontSize: '0.8rem', cursor: 'pointer' }}
          >
            <Printer size={14} /> Imprimir
          </button>
        </div>

        <div className="table-container" style={{ overflow: 'auto', flex: 1, minHeight: 0 }}>
          <table>
            <thead>
              <tr>
                <th>#</th>
                <th>DNI</th>
                <th>Apellidos y nombres</th>
                <th>Cód. modular</th>
                <th>Cargo</th>
                <th>II.EE.</th>
                <th>Tipo serv.</th>
                <th>Fecha término</th>
                <th style={{ textAlign: 'right' }}>Saldo crédito</th>
              </tr>
            </thead>
            <tbody>
              {visibles.length === 0 ? (
                <tr><td colSpan={9} style={{ textAlign: 'center', padding: '1.5rem', color: 'var(--text-secondary)' }}>Sin resultados.</td></tr>
              ) : visibles.map((b, i) => (
                <tr key={b.id} style={b.creditos_vigentes > 0 ? { background: 'rgba(239,68,68,0.08)' } : undefined}>
                  <td style={{ color: 'var(--text-secondary)' }}>{i + 1}</td>
                  <td style={{ fontFamily: 'monospace' }}>{b.dni}</td>
                  <td style={{ fontWeight: 600 }}>{nombreCompleto(b)}</td>
                  <td style={{ fontFamily: 'monospace' }}>{b.codmod}</td>
                  <td>{b.cargo}</td>
                  <td>{b.ii_ee}</td>
                  <td>{b.tipser}</td>
                  <td>{b.fecha_termino ?? '—'}</td>
                  <td style={{ textAlign: 'right', color: b.creditos_vigentes > 0 ? '#fca5a5' : 'var(--text-muted)', fontWeight: b.creditos_vigentes > 0 ? 700 : 400 }}>
                    {b.creditos_vigentes > 0 ? soles(b.saldo_pendiente) : '—'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
};

export default ReporteBajasModal;
