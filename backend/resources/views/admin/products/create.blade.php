@extends('admin.layouts.app')

@section('title', 'Tambah Produk | CFood')
@section('breadcrumb', 'Tambah Produk')

@push('styles')
<link href="{{ asset('css/admin/products/products.css') }}" rel="stylesheet">
@endpush

@section('content')

<div class="page-heading mb-4">
    <div>
        <h2 class="page-title">Tambah Produk</h2>
        <p class="page-description">
            Tambahkan produk baru ke dalam katalog CFood dan tentukan Mitra pemiliknya.
        </p>
    </div>
</div>

@if($errors->any())
<div class="alert alert-danger alert-dismissible fade show" role="alert">
    <strong>Data belum berhasil disimpan.</strong>
    <ul class="mb-0 mt-2">
        @foreach($errors->all() as $error)
        <li>{{ $error }}</li>
        @endforeach
    </ul>
    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
</div>
@endif

<div class="product-table-card p-4">

    <form
        action="{{ route('admin.products.store') }}"
        method="POST"
        enctype="multipart/form-data">

        @csrf

        <div class="row g-3">

            {{-- Mitra --}}
            <div class="col-12">
                <label for="mitra_id" class="form-label fw-semibold">
                    Mitra Pemilik Produk <span class="text-danger">*</span>
                </label>

                <select
                    name="mitra_id"
                    id="mitra_id"
                    class="form-select @error('mitra_id') is-invalid @enderror"
                    required>

                    <option value="">Pilih Mitra</option>

                    @foreach($mitras as $mitra)
                    <option
                        value="{{ $mitra->id }}"
                        @selected(old('mitra_id') == $mitra->id)>

                        {{ $mitra->nama_toko }}
                        @if($mitra->user)
                            - {{ $mitra->user->nama }}
                        @endif

                    </option>
                    @endforeach
                </select>

                @error('mitra_id')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror

                @if($mitras->isEmpty())
                    <small class="text-danger">
                        Belum ada Mitra yang tersedia. Daftarkan Mitra terlebih dahulu.
                    </small>
                @endif
            </div>

            {{-- Nama produk --}}
            <div class="col-md-6">
                <label for="nama" class="form-label fw-semibold">
                    Nama Produk <span class="text-danger">*</span>
                </label>

                <input
                    type="text"
                    name="nama"
                    id="nama"
                    class="form-control @error('nama') is-invalid @enderror"
                    value="{{ old('nama') }}"
                    placeholder="Contoh: Nasi Ayam"
                    maxlength="255"
                    required>

                @error('nama')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Kategori --}}
            <div class="col-md-6">
                <label for="kategori" class="form-label fw-semibold">
                    Kategori
                </label>

                <input
                    type="text"
                    name="kategori"
                    id="kategori"
                    class="form-control @error('kategori') is-invalid @enderror"
                    value="{{ old('kategori') }}"
                    placeholder="Contoh: Makanan Berat"
                    maxlength="255">

                @error('kategori')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Deskripsi --}}
            <div class="col-12">
                <label for="deskripsi" class="form-label fw-semibold">
                    Deskripsi Produk
                </label>

                <textarea
                    name="deskripsi"
                    id="deskripsi"
                    rows="4"
                    class="form-control @error('deskripsi') is-invalid @enderror"
                    placeholder="Masukkan deskripsi produk...">{{ old('deskripsi') }}</textarea>

                @error('deskripsi')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Foto --}}
            <div class="col-12">
                <label for="foto" class="form-label fw-semibold">
                    Foto Produk
                </label>

                <input
                    type="file"
                    name="foto"
                    id="foto"
                    accept=".jpg,.jpeg,.png,.webp"
                    class="form-control @error('foto') is-invalid @enderror">

                <small class="text-muted">
                    Format JPG, JPEG, PNG, atau WEBP. Maksimal 2 MB.
                </small>

                @error('foto')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror

                <div class="mt-3">
                    <img
                        id="photo-preview"
                        src=""
                        alt="Preview foto produk"
                        style="display:none; max-width:180px; max-height:180px; object-fit:cover; border-radius:10px;">
                </div>
            </div>

            {{-- Harga normal --}}
            <div class="col-md-6">
                <label for="harga_original" class="form-label fw-semibold">
                    Harga Normal (Rp) <span class="text-danger">*</span>
                </label>

                <input
                    type="number"
                    name="harga_original"
                    id="harga_original"
                    class="form-control @error('harga_original') is-invalid @enderror"
                    value="{{ old('harga_original') }}"
                    min="0"
                    step="0.01"
                    placeholder="20000"
                    required>

                @error('harga_original')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Harga diskon --}}
            <div class="col-md-6">
                <label for="harga_diskon" class="form-label fw-semibold">
                    Harga Diskon (Rp) <span class="text-danger">*</span>
                </label>

                <input
                    type="number"
                    name="harga_diskon"
                    id="harga_diskon"
                    class="form-control @error('harga_diskon') is-invalid @enderror"
                    value="{{ old('harga_diskon') }}"
                    min="0"
                    step="0.01"
                    placeholder="15000"
                    required>

                @error('harga_diskon')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Stok --}}
            <div class="col-md-6">
                <label for="stok" class="form-label fw-semibold">
                    Stok Produk <span class="text-danger">*</span>
                </label>

                <input
                    type="number"
                    name="stok"
                    id="stok"
                    class="form-control @error('stok') is-invalid @enderror"
                    value="{{ old('stok', 0) }}"
                    min="0"
                    step="1"
                    required>

                @error('stok')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Waktu expired --}}
            <div class="col-md-6">
                <label for="waktu_expired" class="form-label fw-semibold">
                    Waktu Kedaluwarsa <span class="text-danger">*</span>
                </label>

                <input
                    type="datetime-local"
                    name="waktu_expired"
                    id="waktu_expired"
                    class="form-control @error('waktu_expired') is-invalid @enderror"
                    value="{{ old('waktu_expired') }}"
                    required>

                @error('waktu_expired')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

            {{-- Status --}}
            <div class="col-md-6">
                <label for="status" class="form-label fw-semibold">
                    Status Produk <span class="text-danger">*</span>
                </label>

                <select
                    name="status"
                    id="status"
                    class="form-select @error('status') is-invalid @enderror"
                    required>

                    <option value="aktif" @selected(old('status', 'aktif') === 'aktif')>
                        Aktif
                    </option>

                    <option value="habis" @selected(old('status') === 'habis')>
                        Habis
                    </option>

                    <option value="expired" @selected(old('status') === 'expired')>
                        Expired
                    </option>
                </select>

                @error('status')
                    <div class="invalid-feedback">{{ $message }}</div>
                @enderror
            </div>

        </div>

        <hr class="my-4">

        <div class="d-flex flex-wrap justify-content-end gap-2">

            <a
                href="{{ route('admin.products.index') }}"
                class="btn btn-light border">
                <i class="bi bi-arrow-left me-1"></i>
                Kembali
            </a>

            <button
                type="submit"
                class="btn btn-success"
                @disabled($mitras->isEmpty())>
                <i class="bi bi-save me-1"></i>
                Simpan Produk
            </button>

        </div>

    </form>

</div>

@endsection

@push('scripts')
<script>
    document.addEventListener('DOMContentLoaded', function () {
        const inputFoto = document.getElementById('foto');
        const preview = document.getElementById('photo-preview');

        inputFoto.addEventListener('change', function (event) {
            const file = event.target.files[0];

            if (!file) {
                preview.src = '';
                preview.style.display = 'none';
                return;
            }

            if (!file.type.startsWith('image/')) {
                preview.src = '';
                preview.style.display = 'none';
                return;
            }

            preview.src = URL.createObjectURL(file);
            preview.style.display = 'block';
        });
    });
</script>
@endpush
