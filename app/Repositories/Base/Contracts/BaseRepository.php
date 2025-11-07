<?php

declare(strict_types=1);

namespace App\Repositories\Base\Contracts;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

abstract readonly class BaseRepository
{
    private Model $model;

    public function __construct()
    {
        $this->initialize();
    }

    public abstract function getModelName(): string;

    private function initialize(): void
    {
        $this->model = resolve($this->getModelName());
    }

    protected function getModeClone(): Model
    {
        return clone $this->model;
    }

    protected function newModelQuery(): Builder
    {
        return $this->getModeClone()->newModelQuery();
    }

    public function findById(int $id): ?Model
    {
        return $this->newModelQuery()->find($id);
    }
}
