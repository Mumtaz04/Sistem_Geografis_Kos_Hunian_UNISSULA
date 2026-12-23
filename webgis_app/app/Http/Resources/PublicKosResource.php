<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PublicKosResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        // HARD CONSTRAINT: nama_pemilik_internal & kontak_internal tidak pernah diekspos
        return [
            'type' => 'Feature',
            'geometry' => is_string($this->geometry) ? json_decode($this->geometry, true) : $this->geometry,
            'properties' => [
                'id_kos' => $this->id_kos,
                'nama_kos' => $this->nama_kos,
                'jenis_hunian' => $this->jenis_hunian,
                'harga_per_bulan' => $this->harga_per_bulan,
                'jumlah_kamar' => $this->jumlah_kamar,
                'kamar_tersedia' => $this->kamar_tersedia,
                'fasilitas_utama' => $this->fasilitas_utama,
                'jarak_kampus_m' => $this->jarak_kampus_m,
                'nama_kelurahan' => $this->nama_kelurahan,
                'halte_terdekat' => $this->halte_terdekat,
                'jarak_halte_terdekat_m' => $this->jarak_halte_terdekat_m,
                'foto_url' => $this->foto_url,
            ],
        ];
    }
}
