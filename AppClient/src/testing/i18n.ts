// Translation setup for component specs.
//
// Specs used to provide ngx-translate without a loader, so every template
// rendered its raw keys ("TABLE.SORT_BY"). That hides exactly the text axe has
// to judge: `label-content-name-mismatch` (WCAG 2.5.3, Label in Name) compares
// a control's aria-label with its visible text, and a raw key never contains
// the visible text even when the real translation ("Sort by {{column}}") does.
//
// This provider serves the shipped English file synchronously, so the first
// `fixture.detectChanges()` already renders real, interpolated text - the same
// strings a screen reader announces in the running app.

import type { EnvironmentProviders, Provider } from '@angular/core';
import { of, type Observable } from 'rxjs';
import {
  provideTranslateLoader,
  provideTranslateService,
  type TranslateLoader,
  type TranslationObject,
} from '@ngx-translate/core';

import en from '../../public/i18n/en.json';

class EnglishTestLoader implements TranslateLoader {
  getTranslation(): Observable<TranslationObject> {
    return of(en as TranslationObject);
  }
}

/**
 * The English text for a key, interpolated the way ngx-translate does it.
 *
 * For assertions: `expect(cell).toBe(t('DOCUMENTS.DEFAULT_MARK'))` stays tied to
 * the key, so rewording a translation does not break the spec, while still
 * comparing the text the user actually sees. An unknown key throws rather than
 * echoing itself back, so a typo cannot pass by matching the raw key.
 */
export function t(key: string, params: Record<string, unknown> = {}): string {
  const value = key.split('.').reduce<unknown>(
    (node, part) => (node as Record<string, unknown> | undefined)?.[part],
    en,
  );
  if (typeof value !== 'string') {
    throw new Error(`no English translation for ${key}`);
  }
  return value.replace(/\{\{\s*(\w+)\s*\}\}/g, (match, name: string) =>
    name in params ? String(params[name]) : match);
}

/** ngx-translate serving the real English translations, loaded synchronously. */
export function provideTestTranslations(): (Provider | EnvironmentProviders)[] {
  return provideTranslateService({
    loader: provideTranslateLoader(EnglishTestLoader),
    lang: 'en',
    fallbackLang: 'en',
  });
}
