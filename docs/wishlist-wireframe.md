# Wishlist wireframes (low fidelity)

Polish labels below are proposed UI copy. These wireframes define the first version of the owner and recipient flows for approval before frontend implementation.

## Panel

```text
+----------------------------------------------------+
| Witaj [nazwa użytkownika]                          |
|                                                    |
| [dotychczasowe informacje o losowaniu]             |
| [dotychczasowe przyciski losowania]                |
|                                                    |
| Lista życzeń:                                      |
| [Utwórz listę życzeń] / [Otwórz listę życzeń]      |
|                                                    |
| Wyniki losowania (po losowaniu):                   |
| Wylosowałeś/aś [osoba]                             |
| [Zobacz listę życzeń] [Wyślij wynik na e-mail]     |
|                                                    |
| [Wyloguj się] [Usuń konto]                         |
+----------------------------------------------------+
```

The owner's list action is available even before joining or running a lottery. The recipient action appears only when the user has an active lottery result.

## Owner's wishlist

```text
+----------------------------------------------------+
| Lista życzeń                                       |
| Lista jest widoczna dla osoby, która Cię wylosowała.|
|                                                    |
| [prezent: nazwa]                                   |
| [opcjonalny opis]                                  |
| [link 1] [link 2]                                  |
| [Edytuj] [Usuń]                                    |
|                                                    |
| [Dodaj prezent]                                    |
| [Usuń całą listę] [Zamknij]                        |
+----------------------------------------------------+
```

If the list has no items, show "Lista jest pusta." and keep "Dodaj prezent" available. If no list exists yet, the panel button creates it; the owner then opens this view.

## Add or edit a gift

```text
+----------------------------------------------------+
| [Dodaj prezent / Edytuj prezent]                   |
|                                                    |
| Nazwa prezentu * [________________________] 0/50   |
| Opis (opcjonalnie)                                 |
| [__________________________________________] 0/500 |
|                                                    |
| Linki (opcjonalnie)                                |
| [https://________________________] [Usuń link]     |
| [Dodaj link] (maks. 10)                            |
|                                                    |
| [Zapisz] [Anuluj]                                  |
+----------------------------------------------------+
```

Show inline validation for required name, length limits and invalid links. Disable adding gifts at 50 items and adding links at 10 links for one gift.

## Recipient's read-only wishlist

```text
+----------------------------------------------------+
| Lista życzeń wylosowanej osoby                     |
|                                                    |
| [prezent: nazwa]                                   |
| [opcjonalny opis]                                  |
| [link 1] [link 2]                                  |
|                                                    |
| [Zamknij]                                          |
+----------------------------------------------------+
```

For a recipient who has no list, show "Ta osoba nie utworzyła jeszcze listy życzeń." For an existing but empty list, show "Lista życzeń jest pusta." Do not show edit or delete controls.

## Shared states

- Loading: show "Ładowanie listy życzeń…".
- Load or save error: show a clear Polish error and allow retry.
- Saved change with failed notification: show "Lista została zapisana, ale nie udało się powiadomić osoby, która Cię wylosowała."
- No active lottery when a change is saved: show success without implying an email was sent.
- Deleting the whole list requires a confirmation: "Czy na pewno usunąć całą listę życzeń?".
- On narrow screens, stack actions and gift fields vertically; long links wrap or scroll without widening the panel.
