@extends('Template::layouts.frontend')

@section('content')
    @php
        $blogContent = getContent('blog.content', true);
    @endphp
    <section class="blog my-120">
        <div class="container">
            <div class="section-heading">
                <div class="section-heading__tagline" data-aos="fade-up" data-aos-duration="1500" data-aos-delay="100">
                    <span class="text--gradient">{{ __($blogContent?->data_values?->heading ?? '') }}</span>
                </div>
                <h2 class="section-heading__title"data-aos="fade-up" data-aos-duration="1500" data-aos-delay="200">
                    {{ __($blogContent?->data_values?->subheading ?? '') }}
                </h2>
                <p class="section-heading__desc" data-aos="fade-up" data-aos-duration="1500" data-aos-delay="300">
                    {{ __($blogContent?->data_values?->short_details ?? '') }}
                </p>
            </div>
            <div class="row justify-content-center gy-4">
                @include('Template::partials.blogs')
            </div>

            @if ($blogs->hasPages())
                <div class="pagination-wrapper">
                    {{ paginateLinks($blogs) }}
                </div>
            @endif
        </div>
    </section>


    @if (isset($sections->secs) && $sections->secs != null)
        @foreach (json_decode($sections->secs) as $sec)
            @include('Template::sections.' . $sec)
        @endforeach
    @endif
@endsection
