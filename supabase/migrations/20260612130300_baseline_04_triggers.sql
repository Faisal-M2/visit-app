-- Baseline: triggers. Includes on_auth_user_created on auth.users (creates a profiles row).

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user();

