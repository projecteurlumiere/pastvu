# Response classes

Everything in this directory wraps a raw PastVu API response body.
The objects these classes yield live in `../model/`.

## Hierarchy

```
BasicResponse
├── InformationResponse        ← Pastvu.photo_info / Pastvu.photo      (photo.giveForPage)
├── BoundsResponse             ← Pastvu.by_bounds                      (photo.getByBounds)
└── Collection
    ├── CommentCollection      ← Pastvu.comments                       (comment.giveForObj)
    ├── PhotoCollection        ← Pastvu.nearest_photos                 (photo.giveNearestPhotos)
    │                            BoundsResponse#photos
    └── ClusterCollection      ← BoundsResponse#clusters
```