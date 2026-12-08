import {
  AfterViewInit,
  Component,
  ElementRef,
  OnDestroy,
  ViewChild,
  effect,
  inject,
  signal,
} from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { SessionService } from './core/session.service';

const COLOR_SCHEME_KEY = 'color-scheme';

@Component({
  selector: 'app-root',
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  templateUrl: './app.html',
  styleUrl: './app.css',
})
export class App implements AfterViewInit, OnDestroy {
  readonly session = inject(SessionService);
  readonly isWide = signal(true);

  @ViewChild('headerEl') private headerRef?: ElementRef<HTMLElement>;
  @ViewChild('innerEl') private innerRef?: ElementRef<HTMLDivElement>;
  @ViewChild('menuEl') private menuRef?: ElementRef<HTMLUListElement>;

  private observer?: ResizeObserver;
  private lastNarrowWidth = 0;
  private syncLayoutFn?: () => void;

  private readonly onStorage = (event: StorageEvent): void => {
    if (event.key === COLOR_SCHEME_KEY) {
      this.aplicarMetaColorScheme(event.newValue);
    }
  };

  constructor() {
    effect(() => {
      this.session.estaAutenticado();
      this.session.rol();
      if (typeof requestAnimationFrame !== 'undefined') {
        requestAnimationFrame(() => this.syncLayoutFn?.());
      }
    });
  }

  ngAfterViewInit(): void {
    if (typeof window !== 'undefined') {
      window.addEventListener('storage', this.onStorage);
    }

    const header = this.headerRef?.nativeElement;
    const inner = this.innerRef?.nativeElement;
    if (!header || !inner || typeof ResizeObserver === 'undefined') {
      return;
    }

    const syncLayout = () => {
      const menu = this.menuRef?.nativeElement;
      if (!menu) {
        this.isWide.set(true);
        header.classList.add('is-wide');
        return;
      }

      const currentWidth = header.clientWidth;
      if (!this.isWide() && currentWidth <= this.lastNarrowWidth) {
        return;
      }

      header.classList.add('is-measuring', 'is-wide');
      menu.removeAttribute('popover');
      const fits = inner.scrollWidth <= inner.clientWidth;
      this.isWide.set(fits);

      if (!fits) {
        header.classList.remove('is-wide');
        menu.setAttribute('popover', 'auto');
        this.lastNarrowWidth = currentWidth;
      } else {
        this.lastNarrowWidth = 0;
      }

      requestAnimationFrame(() => header.classList.remove('is-measuring'));
    };

    this.syncLayoutFn = syncLayout;
    syncLayout();
    this.observer = new ResizeObserver(() => syncLayout());
    this.observer.observe(header);
  }

  ngOnDestroy(): void {
    this.observer?.disconnect();
    if (typeof window !== 'undefined') {
      window.removeEventListener('storage', this.onStorage);
    }
  }

  cerrarMenuPopover(): void {
    const menu = this.menuRef?.nativeElement as
      | (HTMLUListElement & { hidePopover?: () => void })
      | undefined;
    if (
      !this.isWide() &&
      menu?.matches(':popover-open') &&
      typeof menu.hidePopover === 'function'
    ) {
      menu.hidePopover();
    }
  }

  toggleColorScheme(): void {
    if (typeof window === 'undefined' || typeof document === 'undefined') return;
    const systemPrefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
    const systemScheme = systemPrefersDark ? 'dark' : 'light';
    let stored: string | null = null;
    try {
      stored = localStorage.getItem(COLOR_SCHEME_KEY);
    } catch {
      stored = null;
    }

    const rendered = stored === 'dark' || stored === 'light' ? stored : systemScheme;
    const target = rendered === 'dark' ? 'light' : 'dark';

    try {
      if (target === systemScheme) {
        localStorage.removeItem(COLOR_SCHEME_KEY);
        this.aplicarMetaColorScheme(null);
      } else {
        localStorage.setItem(COLOR_SCHEME_KEY, target);
        this.aplicarMetaColorScheme(target);
      }
    } catch {
      this.aplicarMetaColorScheme(target);
    }
  }

  private aplicarMetaColorScheme(valor: string | null): void {
    const meta = document.querySelector<HTMLMetaElement>('meta[name="color-scheme"]');
    if (meta) {
      meta.content = valor === 'dark' || valor === 'light' ? valor : 'light dark';
    }
  }
}
