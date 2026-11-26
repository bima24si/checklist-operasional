import { Icon } from '../ui.jsx'

export default function PendingApprovalScreen({ name, approvalStatus, onLogout }) {
  const isDisabled = approvalStatus === 'disabled'

  return (
    <main className="login-page">
      <section className="login-card approval-pending-card">
        <div className="login-brand" aria-label="BRI Operasional Bank">
          <span className="brand-mark" aria-hidden="true">
            <img src="/bri-logo.png" alt="" />
          </span>
          <span className="brand-copy"><strong>BRI</strong><small>OPERASIONAL BANK</small></span>
        </div>
        <span className={`approval-pending-icon ${isDisabled ? 'approval-disabled-icon' : ''}`}><Icon name={isDisabled ? 'close' : 'clock'} size={23} /></span>
        <div className="login-heading">
          <span className="eyebrow">{isDisabled ? 'AKUN PEGAWAI' : 'PENDAFTARAN PEGAWAI'}</span>
          <h1>{isDisabled ? 'Akun dinonaktifkan' : 'Menunggu persetujuan'}</h1>
          <p>{isDisabled
            ? `Akun ${name} telah dinonaktifkan oleh supervisor. Hubungi supervisor jika Anda memerlukan bantuan.`
            : `Akun ${name} belum dapat digunakan. Supervisor perlu menyetujui pendaftaran Anda terlebih dahulu.`}</p>
        </div>
        <button type="button" className="login-submit" onClick={onLogout}>Keluar dan kembali ke halaman masuk<Icon name="logout" size={16} /></button>
      </section>
      <span className="login-footer">BRI <i>·</i> Internal Compliance</span>
    </main>
  )
}
