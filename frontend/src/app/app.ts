import { AfterViewInit, Component, ElementRef, OnDestroy, ViewChild, inject, signal } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { SessionService } from './core/session.service';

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

  ngAfterViewInit(): void {
    const header = this.headerRef?.nativeElement;
    const inner = this.innerRef?.nativeElement;
    const menu = this.menuRef?.nativeElement;
    if (!header || !inner || !menu || typeof ResizeObserver === 'undefined') {
      return;
    }

    const syncLayout = () => {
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

    syncLayout();
    this.observer = new ResizeObserver(() => syncLayout());
    this.observer.observe(header);
    this.observer.observe(menu);
  }

  ngOnDestroy(): void {
    this.observer?.disconnect();
  }

  cerrarMenuPopover(): void {
    const menu = this.menuRef?.nativeElement as (HTMLUListElement & { hidePopover?: () => void }) | undefined;
    if (!this.isWide() && menu?.matches(':popover-open') && typeof menu.hidePopover === 'function') {
      menu.hidePopover();
    }
  }
}
