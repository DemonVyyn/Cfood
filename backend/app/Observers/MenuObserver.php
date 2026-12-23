<?php

namespace App\Observers;

use App\Models\Menu;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

class MenuObserver
{
    /**
     * Audit ketika produk berhasil dibuat.
     */
    public function created(Menu $menu): void
    {
        $this->writeAudit(
            'CREATE',
            $menu,
            [
                'description' => 'Mitra menambahkan produk baru.',
                'new_values' => $menu->getAttributes(),
            ]
        );
    }

    /**
     * Audit ketika produk berhasil diperbarui.
     */
    public function updated(Menu $menu): void
    {
        $changes = $menu->getChanges();

        $ignoredFields = [
            'updated_at',
            'created_at',
        ];

        $changedFields = array_diff(
            array_keys($changes),
            $ignoredFields
        );

        if (empty($changedFields)) {
            return;
        }

        $oldValues = [];
        $newValues = [];

        foreach ($changedFields as $field) {
            $oldValues[$field] = $menu->getOriginal($field);
            $newValues[$field] = $menu->getAttribute($field);
        }

        $this->writeAudit(
            'UPDATE',
            $menu,
            [
                'description' => 'Mitra memperbarui data produk.',
                'old_values' => $oldValues,
                'new_values' => $newValues,
            ]
        );
    }

    /**
     * Audit ketika produk berhasil dihapus.
     */
    public function deleted(Menu $menu): void
    {
        $this->writeAudit(
            'DELETE',
            $menu,
            [
                'description' => 'Mitra menghapus produk.',
                'deleted_values' => $menu->getAttributes(),
            ]
        );
    }

    /**
     * Menyimpan audit ke tabel audit_logs.
     */
    private function writeAudit(
        string $action,
        Menu $menu,
        array $details
    ): void {
        $user = Auth::user();

        DB::table('audit_logs')->insert([
            'actor_id' => $user?->id,
            'actor_role' => $user?->role ?? 'guest',
            'action' => $action,
            'object_type' => 'menu',
            'object_id' => (string) $menu->id,
            'result' => 'success',
            'description' => json_encode(
                $details,
                JSON_UNESCAPED_UNICODE |
                JSON_UNESCAPED_SLASHES
            ),
            'ip_address' => request()->ip(),
            'event_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
