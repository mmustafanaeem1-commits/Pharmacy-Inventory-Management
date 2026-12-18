--
-- PostgreSQL database dump
--


-- Dumped from database version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)
-- Dumped by pg_dump version 16.16 (Ubuntu 16.16-0ubuntu0.24.04.1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activity_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.activity_logs (
    id integer NOT NULL,
    user_id integer,
    action character varying(80) NOT NULL,
    details character varying(500),
    ip_address character varying(64),
    created_at timestamp without time zone NOT NULL
);


--
-- Name: activity_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.activity_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: activity_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.activity_logs_id_seq OWNED BY public.activity_logs.id;


--
-- Name: batches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.batches (
    id integer NOT NULL,
    medicine_id integer NOT NULL,
    supplier_id integer,
    branch_id integer,
    batch_number character varying(60) NOT NULL,
    expiry_date date NOT NULL,
    purchase_price numeric(10,2) NOT NULL,
    quantity integer NOT NULL,
    received_date date NOT NULL,
    CONSTRAINT ck_batch_purchase_price CHECK ((purchase_price >= (0)::numeric)),
    CONSTRAINT ck_batch_quantity CHECK ((quantity >= 0))
);


--
-- Name: batches_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.batches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: batches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.batches_id_seq OWNED BY public.batches.id;


--
-- Name: branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branches (
    id integer NOT NULL,
    name character varying(80) NOT NULL,
    address character varying(255),
    is_active boolean NOT NULL
);


--
-- Name: branches_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.branches_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: branches_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.branches_id_seq OWNED BY public.branches.id;


--
-- Name: cashier_shifts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cashier_shifts (
    id integer NOT NULL,
    user_id integer NOT NULL,
    branch_id integer,
    opened_at timestamp without time zone NOT NULL,
    closed_at timestamp without time zone,
    opening_cash numeric(12,2) NOT NULL,
    expected_cash numeric(12,2),
    actual_cash numeric(12,2),
    difference numeric(12,2),
    notes character varying(255),
    CONSTRAINT ck_shift_opening CHECK ((opening_cash >= (0)::numeric))
);


--
-- Name: cashier_shifts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.cashier_shifts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: cashier_shifts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.cashier_shifts_id_seq OWNED BY public.cashier_shifts.id;


--
-- Name: categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categories (
    id integer NOT NULL,
    name character varying(80) NOT NULL,
    description character varying(255)
);


--
-- Name: categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.categories_id_seq OWNED BY public.categories.id;


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    phone character varying(30),
    email character varying(120),
    loyalty_points integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_customer_points CHECK ((loyalty_points >= 0))
);


--
-- Name: customers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.customers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: customers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.customers_id_seq OWNED BY public.customers.id;


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expenses (
    id integer NOT NULL,
    category character varying(60) NOT NULL,
    description character varying(255),
    amount numeric(12,2) NOT NULL,
    expense_date date NOT NULL,
    payment_method character varying(10) NOT NULL,
    branch_id integer,
    created_by_id integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_expense_amount CHECK ((amount > (0)::numeric)),
    CONSTRAINT ck_expense_method CHECK (((payment_method)::text = ANY ((ARRAY['cash'::character varying, 'bank'::character varying])::text[])))
);


--
-- Name: expenses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.expenses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: expenses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.expenses_id_seq OWNED BY public.expenses.id;


--
-- Name: login_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.login_logs (
    id integer NOT NULL,
    user_id integer,
    username character varying(50) NOT NULL,
    success boolean NOT NULL,
    reason character varying(120),
    ip_address character varying(64),
    created_at timestamp without time zone NOT NULL
);


--
-- Name: login_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.login_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: login_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.login_logs_id_seq OWNED BY public.login_logs.id;


--
-- Name: loyalty_transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.loyalty_transactions (
    id integer NOT NULL,
    customer_id integer NOT NULL,
    sale_id integer,
    branch_id integer,
    type character varying(20) NOT NULL,
    points integer NOT NULL,
    balance_after integer NOT NULL,
    reason character varying(255),
    expires_at timestamp without time zone,
    user_id integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_loyalty_balance CHECK ((balance_after >= 0)),
    CONSTRAINT ck_loyalty_nonzero CHECK ((points <> 0)),
    CONSTRAINT ck_loyalty_type CHECK (((type)::text = ANY ((ARRAY['earned'::character varying, 'redeemed'::character varying, 'refund_adjustment'::character varying, 'manual_adjustment'::character varying, 'expired'::character varying])::text[])))
);


--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.loyalty_transactions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.loyalty_transactions_id_seq OWNED BY public.loyalty_transactions.id;


--
-- Name: medicines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medicines (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    active_ingredient character varying(160),
    category_id integer NOT NULL,
    manufacturer character varying(120),
    barcode character varying(50),
    description text,
    dosage_form character varying(40),
    strength character varying(40),
    pack_size character varying(60),
    purchase_price numeric(10,2) NOT NULL,
    selling_price numeric(10,2) NOT NULL,
    min_stock_level integer NOT NULL,
    requires_prescription boolean NOT NULL,
    is_temperature_sensitive boolean NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_medicine_min_stock CHECK ((min_stock_level >= 0)),
    CONSTRAINT ck_medicine_purchase_price CHECK ((purchase_price >= (0)::numeric)),
    CONSTRAINT ck_medicine_selling_price CHECK ((selling_price >= (0)::numeric))
);


--
-- Name: medicines_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.medicines_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: medicines_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.medicines_id_seq OWNED BY public.medicines.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    code character varying(80) NOT NULL,
    description character varying(255)
);


--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: purchase_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_items (
    id integer NOT NULL,
    purchase_id integer NOT NULL,
    medicine_id integer NOT NULL,
    batch_id integer,
    quantity integer NOT NULL,
    unit_cost numeric(10,2) NOT NULL,
    line_total numeric(12,2) NOT NULL,
    CONSTRAINT ck_purchase_item_cost CHECK ((unit_cost >= (0)::numeric)),
    CONSTRAINT ck_purchase_item_qty CHECK ((quantity > 0))
);


--
-- Name: purchase_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchase_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: purchase_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.purchase_items_id_seq OWNED BY public.purchase_items.id;


--
-- Name: purchases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchases (
    id integer NOT NULL,
    purchase_number character varying(40) NOT NULL,
    supplier_id integer NOT NULL,
    branch_id integer,
    created_by_id integer NOT NULL,
    purchase_date date NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    amount_paid numeric(12,2) NOT NULL,
    payment_status character varying(20) NOT NULL,
    notes character varying(255),
    CONSTRAINT ck_purchase_paid CHECK ((amount_paid >= (0)::numeric)),
    CONSTRAINT ck_purchase_status CHECK (((payment_status)::text = ANY ((ARRAY['unpaid'::character varying, 'partial'::character varying, 'paid'::character varying])::text[]))),
    CONSTRAINT ck_purchase_total CHECK ((total_amount >= (0)::numeric))
);


--
-- Name: purchases_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.purchases_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: purchases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.purchases_id_seq OWNED BY public.purchases.id;


--
-- Name: returns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.returns (
    id integer NOT NULL,
    sale_id integer NOT NULL,
    sale_item_id integer NOT NULL,
    quantity integer NOT NULL,
    refund_amount numeric(12,2) NOT NULL,
    reason character varying(255) NOT NULL,
    restocked boolean NOT NULL,
    user_id integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_return_amount CHECK ((refund_amount >= (0)::numeric)),
    CONSTRAINT ck_return_qty CHECK ((quantity > 0))
);


--
-- Name: returns_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.returns_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: returns_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.returns_id_seq OWNED BY public.returns.id;


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id integer NOT NULL,
    permission_id integer NOT NULL
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(50) NOT NULL,
    description character varying(255)
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: sale_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_items (
    id integer NOT NULL,
    sale_id integer NOT NULL,
    medicine_id integer NOT NULL,
    batch_id integer NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    line_total numeric(12,2) NOT NULL,
    CONSTRAINT ck_sale_item_price CHECK ((unit_price >= (0)::numeric)),
    CONSTRAINT ck_sale_item_qty CHECK ((quantity > 0))
);


--
-- Name: sale_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sale_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sale_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sale_items_id_seq OWNED BY public.sale_items.id;


--
-- Name: sales; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sales (
    id integer NOT NULL,
    invoice_number character varying(40) NOT NULL,
    receipt_token character varying(64) NOT NULL,
    customer_id integer,
    branch_id integer,
    request_id character varying(64),
    loyalty_points_before integer DEFAULT 0 NOT NULL,
    loyalty_points_used integer DEFAULT 0 NOT NULL,
    loyalty_discount numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    loyalty_points_earned integer DEFAULT 0 NOT NULL,
    loyalty_points_after integer DEFAULT 0 NOT NULL,
    cashier_id integer NOT NULL,
    sale_date timestamp without time zone NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    discount numeric(12,2) NOT NULL,
    tax numeric(12,2) NOT NULL,
    total numeric(12,2) NOT NULL,
    payment_method character varying(20) NOT NULL,
    status character varying(20) NOT NULL,
    CONSTRAINT ck_sale_amounts CHECK (((subtotal >= (0)::numeric) AND (discount >= (0)::numeric) AND (tax >= (0)::numeric) AND (total >= (0)::numeric))),
    CONSTRAINT ck_sale_payment CHECK (((payment_method)::text = ANY ((ARRAY['cash'::character varying, 'card'::character varying, 'online'::character varying])::text[]))),
    CONSTRAINT ck_sale_status CHECK (((status)::text = ANY ((ARRAY['completed'::character varying, 'partially_refunded'::character varying, 'refunded'::character varying])::text[])))
);


--
-- Name: sales_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sales_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sales_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sales_id_seq OWNED BY public.sales.id;


--
-- Name: settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settings (
    key character varying(60) NOT NULL,
    value character varying(120) NOT NULL
);


--
-- Name: stock_movements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stock_movements (
    id integer NOT NULL,
    medicine_id integer NOT NULL,
    batch_id integer NOT NULL,
    branch_id integer,
    movement_type character varying(20) NOT NULL,
    quantity_change integer NOT NULL,
    quantity_after integer NOT NULL,
    reason character varying(255) NOT NULL,
    reference_type character varying(30),
    reference_id integer,
    user_id integer NOT NULL,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_movement_after CHECK ((quantity_after >= 0)),
    CONSTRAINT ck_movement_nonzero CHECK ((quantity_change <> 0)),
    CONSTRAINT ck_movement_type CHECK (((movement_type)::text = ANY ((ARRAY['purchase'::character varying, 'sale'::character varying, 'return'::character varying, 'adjustment'::character varying, 'damaged'::character varying, 'expired'::character varying, 'missing'::character varying, 'transfer'::character varying])::text[])))
);


--
-- Name: stock_movements_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stock_movements_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stock_movements_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stock_movements_id_seq OWNED BY public.stock_movements.id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    contact_person character varying(120),
    phone character varying(30),
    email character varying(120),
    address character varying(255),
    is_active boolean NOT NULL,
    created_at timestamp without time zone NOT NULL
);


--
-- Name: suppliers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.suppliers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: suppliers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.suppliers_id_seq OWNED BY public.suppliers.id;


--
-- Name: temperature_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.temperature_records (
    id integer NOT NULL,
    location character varying(80) NOT NULL,
    temperature_c numeric(5,2) NOT NULL,
    safe_min numeric(5,2) NOT NULL,
    safe_max numeric(5,2) NOT NULL,
    branch_id integer,
    recorded_by_id integer NOT NULL,
    recorded_at timestamp without time zone NOT NULL,
    notes character varying(255)
);


--
-- Name: temperature_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.temperature_records_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: temperature_records_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.temperature_records_id_seq OWNED BY public.temperature_records.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    full_name character varying(120) NOT NULL,
    username character varying(50) NOT NULL,
    email character varying(120),
    phone character varying(30),
    password_hash character varying(255) NOT NULL,
    role_id integer NOT NULL,
    branch_id integer,
    is_active_account boolean NOT NULL,
    must_change_password boolean NOT NULL,
    failed_login_attempts integer NOT NULL,
    locked_until timestamp without time zone,
    last_login_at timestamp without time zone,
    created_at timestamp without time zone NOT NULL,
    CONSTRAINT ck_users_failed_attempts CHECK ((failed_login_attempts >= 0))
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: activity_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs ALTER COLUMN id SET DEFAULT nextval('public.activity_logs_id_seq'::regclass);


--
-- Name: batches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches ALTER COLUMN id SET DEFAULT nextval('public.batches_id_seq'::regclass);


--
-- Name: branches id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches ALTER COLUMN id SET DEFAULT nextval('public.branches_id_seq'::regclass);


--
-- Name: cashier_shifts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cashier_shifts ALTER COLUMN id SET DEFAULT nextval('public.cashier_shifts_id_seq'::regclass);


--
-- Name: categories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories ALTER COLUMN id SET DEFAULT nextval('public.categories_id_seq'::regclass);


--
-- Name: customers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers ALTER COLUMN id SET DEFAULT nextval('public.customers_id_seq'::regclass);


--
-- Name: expenses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses ALTER COLUMN id SET DEFAULT nextval('public.expenses_id_seq'::regclass);


--
-- Name: login_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_logs ALTER COLUMN id SET DEFAULT nextval('public.login_logs_id_seq'::regclass);


--
-- Name: loyalty_transactions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions ALTER COLUMN id SET DEFAULT nextval('public.loyalty_transactions_id_seq'::regclass);


--
-- Name: medicines id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines ALTER COLUMN id SET DEFAULT nextval('public.medicines_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: purchase_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_items ALTER COLUMN id SET DEFAULT nextval('public.purchase_items_id_seq'::regclass);


--
-- Name: purchases id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases ALTER COLUMN id SET DEFAULT nextval('public.purchases_id_seq'::regclass);


--
-- Name: returns id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.returns ALTER COLUMN id SET DEFAULT nextval('public.returns_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: sale_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_items ALTER COLUMN id SET DEFAULT nextval('public.sale_items_id_seq'::regclass);


--
-- Name: sales id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales ALTER COLUMN id SET DEFAULT nextval('public.sales_id_seq'::regclass);


--
-- Name: stock_movements id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements ALTER COLUMN id SET DEFAULT nextval('public.stock_movements_id_seq'::regclass);


--
-- Name: suppliers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN id SET DEFAULT nextval('public.suppliers_id_seq'::regclass);


--
-- Name: temperature_records id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temperature_records ALTER COLUMN id SET DEFAULT nextval('public.temperature_records_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: activity_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: batches; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.batches VALUES (2, 1, 1, 1, 'PAN-2509', '2027-03-02', 6.50, 120, '2026-09-17');
INSERT INTO public.batches VALUES (6, 4, 2, 1, 'AUG-2511', '2027-01-14', 330.00, 25, '2026-09-17');
INSERT INTO public.batches VALUES (10, 8, 3, 1, 'GAV-2606', '2027-11-12', 350.00, 18, '2026-09-17');
INSERT INTO public.batches VALUES (20, 18, 3, 1, 'CAD-2508', '2026-11-27', 190.00, 14, '2026-09-17');
INSERT INTO public.batches VALUES (1, 1, 1, 1, 'PAN-2601', '2028-02-10', 6.50, 300, '2026-09-17');
INSERT INTO public.batches VALUES (3, 2, 1, 1, 'BRU-2602', '2028-01-01', 9.00, 150, '2026-09-17');
INSERT INTO public.batches VALUES (4, 3, 2, 1, 'CAL-2512', '2027-02-10', 95.00, 40, '2026-09-17');
INSERT INTO public.batches VALUES (5, 4, 2, 1, 'AUG-2603', '2028-04-30', 330.00, 60, '2026-09-17');
INSERT INTO public.batches VALUES (7, 5, 2, 1, 'AMX-2604', '2028-03-21', 120.00, 70, '2026-09-17');
INSERT INTO public.batches VALUES (8, 6, 3, 1, 'FLG-2510', '2027-03-12', 70.00, 45, '2026-09-17');
INSERT INTO public.batches VALUES (9, 7, 3, 1, 'RIS-2605', '2028-08-08', 150.00, 90, '2026-09-17');
INSERT INTO public.batches VALUES (11, 9, 1, 1, 'ORS-2607', '2028-11-16', 18.00, 200, '2026-09-17');
INSERT INTO public.batches VALUES (12, 10, 2, 1, 'ZYR-2608', '2028-05-20', 85.00, 8, '2026-09-17');
INSERT INTO public.batches VALUES (13, 11, 1, 1, 'ARI-2609', '2028-01-31', 11.00, 140, '2026-09-17');
INSERT INTO public.batches VALUES (14, 12, 3, 1, 'GLU-2610', '2028-04-10', 160.00, 80, '2026-09-17');
INSERT INTO public.batches VALUES (15, 13, 2, 1, 'LAN-2611', '2027-06-25', 2900.00, 10, '2026-09-17');
INSERT INTO public.batches VALUES (16, 14, 2, 1, 'NOR-2612', '2028-09-17', 180.00, 60, '2026-09-17');
INSERT INTO public.batches VALUES (17, 15, 2, 1, 'LIP-2613', '2028-07-29', 420.00, 50, '2026-09-17');
INSERT INTO public.batches VALUES (18, 16, 1, 1, 'VEN-2614', '2027-10-13', 520.00, 22, '2026-09-17');
INSERT INTO public.batches VALUES (19, 17, 3, 1, 'SUR-2615', '2028-03-01', 280.00, 55, '2026-09-17');
INSERT INTO public.batches VALUES (21, 18, 3, 1, 'CAD-2616', '2027-12-17', 190.00, 30, '2026-09-17');
INSERT INTO public.batches VALUES (22, 19, 1, 1, 'BET-2617', '2027-01-22', 160.00, 35, '2026-09-17');
INSERT INTO public.batches VALUES (23, 20, 1, 1, 'DET-2618', '2028-12-06', 280.00, 28, '2026-09-17');
INSERT INTO public.batches VALUES (25, 1, 2, 2, 'PAN-B2-2510', '2027-01-26', 6.50, 60, '2026-09-17');
INSERT INTO public.batches VALUES (28, 4, 1, 2, 'AUG-B2-2508', '2026-11-12', 330.00, 12, '2026-09-17');
INSERT INTO public.batches VALUES (34, 11, 3, 2, 'ARI-B2-2509', '2026-12-07', 11.00, 40, '2026-09-17');
INSERT INTO public.batches VALUES (41, 19, 2, 2, 'BET-B2-2615', '2027-07-05', 160.00, 50, '2026-09-17');
INSERT INTO public.batches VALUES (24, 1, 2, 2, 'PAN-B2-2602', '2027-07-05', 6.50, 90, '2026-09-17');
INSERT INTO public.batches VALUES (26, 2, 3, 2, 'BRU-B2-2601', '2027-01-01', 9.00, 80, '2026-09-17');
INSERT INTO public.batches VALUES (27, 4, 1, 2, 'AUG-B2-2604', '2027-10-23', 330.00, 15, '2026-09-17');
INSERT INTO public.batches VALUES (29, 6, 3, 2, 'FLG-B2-2606', '2028-02-10', 70.00, 40, '2026-09-17');
INSERT INTO public.batches VALUES (30, 7, 2, 2, 'RIS-B2-2603', '2027-01-11', 150.00, 30, '2026-09-17');
INSERT INTO public.batches VALUES (31, 8, 1, 2, 'GAV-B2-2607', '2027-08-24', 350.00, 25, '2026-09-17');
INSERT INTO public.batches VALUES (32, 9, 2, 2, 'ORS-B2-2605', '2028-04-30', 18.00, 120, '2026-09-17');
INSERT INTO public.batches VALUES (33, 10, 1, 2, 'ZYR-B2-2608', '2028-04-10', 85.00, 60, '2026-09-17');
INSERT INTO public.batches VALUES (35, 12, 1, 2, 'GLU-B2-2609', '2027-03-17', 160.00, 30, '2026-09-17');
INSERT INTO public.batches VALUES (36, 13, 2, 2, 'LAN-B2-2610', '2027-05-16', 2900.00, 4, '2026-09-17');
INSERT INTO public.batches VALUES (37, 14, 2, 2, 'NOR-B2-2611', '2028-04-30', 180.00, 35, '2026-09-17');
INSERT INTO public.batches VALUES (38, 15, 3, 2, 'LIP-B2-2612', '2027-02-10', 420.00, 45, '2026-09-17');
INSERT INTO public.batches VALUES (39, 16, 1, 2, 'VEN-B2-2613', '2027-09-23', 520.00, 12, '2026-09-17');
INSERT INTO public.batches VALUES (40, 18, 3, 2, 'CAD-B2-2614', '2027-10-13', 190.00, 25, '2026-09-17');
INSERT INTO public.batches VALUES (42, 20, 1, 2, 'DET-B2-2616', '2028-08-08', 280.00, 40, '2026-09-17');


--
-- Data for Name: branches; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.branches VALUES (1, 'Branch 1 - Main', 'Lahore (demo)', true);
INSERT INTO public.branches VALUES (2, 'Branch 2', 'Lahore (demo)', true);


--
-- Data for Name: cashier_shifts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.categories VALUES (1, 'Pain & Fever', NULL);
INSERT INTO public.categories VALUES (2, 'Antibiotics', NULL);
INSERT INTO public.categories VALUES (3, 'Gastrointestinal', NULL);
INSERT INTO public.categories VALUES (4, 'Allergy & Cold', NULL);
INSERT INTO public.categories VALUES (5, 'Diabetes', NULL);
INSERT INTO public.categories VALUES (6, 'Cardiovascular', NULL);
INSERT INTO public.categories VALUES (7, 'Respiratory', NULL);
INSERT INTO public.categories VALUES (8, 'Vitamins & Supplements', NULL);
INSERT INTO public.categories VALUES (9, 'First Aid & Antiseptics', NULL);


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.customers VALUES (1, 'Walk-in Customer', NULL, NULL, 0, '2026-12-17 14:28:49.068555');
INSERT INTO public.customers VALUES (2, 'Ayesha Khan (demo)', '0300-1111111', NULL, 1032, '2026-12-17 14:28:49.07006');
INSERT INTO public.customers VALUES (3, 'Hamza Ali (demo)', '0300-2222222', 'hamza.demo@example.com', 928, '2026-12-17 14:28:49.072205');


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.expenses VALUES (1, 'Rent', 'Branch 1 shop rent', 8000.00, '2026-12-14', 'bank', 1, 1, '2026-12-17 14:28:49.991393');
INSERT INTO public.expenses VALUES (2, 'Salaries', 'Staff salaries', 12000.00, '2026-12-15', 'bank', 1, 1, '2026-12-17 14:28:49.991398');
INSERT INTO public.expenses VALUES (3, 'Electricity', 'Monthly bill', 3200.00, '2026-12-11', 'cash', 1, 1, '2026-12-17 14:28:49.991399');
INSERT INTO public.expenses VALUES (4, 'Rent', 'Branch 2 shop rent', 6000.00, '2026-12-13', 'bank', 2, 1, '2026-12-17 14:28:50.85954');
INSERT INTO public.expenses VALUES (5, 'Salaries', 'Staff salaries', 9000.00, '2026-12-15', 'bank', 2, 1, '2026-12-17 14:28:50.859544');
INSERT INTO public.expenses VALUES (6, 'Transport', 'Stock delivery from Branch 1', 1500.00, '2026-12-09', 'cash', 2, 1, '2026-12-17 14:28:50.859545');


--
-- Data for Name: login_logs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: loyalty_transactions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.loyalty_transactions VALUES (1, 3, 2, 1, 'earned', 1, 1, 'Purchase INV-20260918-0002', NULL, 2, '2026-09-18 05:21:00');
INSERT INTO public.loyalty_transactions VALUES (2, 2, 4, 1, 'earned', 8, 8, 'Purchase INV-20260918-0004', NULL, 2, '2026-09-18 08:36:00');
INSERT INTO public.loyalty_transactions VALUES (3, 3, 5, 1, 'earned', 8, 9, 'Purchase INV-20260918-0005', NULL, 2, '2026-09-18 09:52:00');
INSERT INTO public.loyalty_transactions VALUES (4, 3, 17, 1, 'earned', 2, 11, 'Purchase INV-20260919-0009', NULL, 2, '2026-09-19 15:38:00');
INSERT INTO public.loyalty_transactions VALUES (5, 3, 24, 1, 'earned', 4, 15, 'Purchase INV-20260920-0007', NULL, 2, '2026-09-20 08:31:00');
INSERT INTO public.loyalty_transactions VALUES (6, 3, 26, 1, 'earned', 2, 17, 'Purchase INV-20260921-0001', NULL, 1, '2026-09-21 04:42:00');
INSERT INTO public.loyalty_transactions VALUES (7, 3, 27, 1, 'earned', 4, 21, 'Purchase INV-20260921-0002', NULL, 2, '2026-09-21 04:45:00');
INSERT INTO public.loyalty_transactions VALUES (8, 2, 28, 1, 'earned', 2, 10, 'Purchase INV-20260921-0003', NULL, 2, '2026-09-21 07:35:00');
INSERT INTO public.loyalty_transactions VALUES (9, 3, 30, 1, 'earned', 1, 22, 'Purchase INV-20260921-0005', NULL, 2, '2026-09-21 08:51:00');
INSERT INTO public.loyalty_transactions VALUES (10, 3, 33, 1, 'earned', 9, 31, 'Purchase INV-20260921-0008', NULL, 2, '2026-09-21 12:37:00');
INSERT INTO public.loyalty_transactions VALUES (11, 2, 40, 1, 'earned', 1, 11, 'Purchase INV-20260922-0003', NULL, 2, '2026-09-22 09:07:00');
INSERT INTO public.loyalty_transactions VALUES (12, 2, 43, 1, 'earned', 8, 19, 'Purchase INV-20260922-0006', NULL, 2, '2026-09-22 10:12:00');
INSERT INTO public.loyalty_transactions VALUES (13, 2, 47, 1, 'earned', 5, 24, 'Purchase INV-20260923-0002', NULL, 2, '2026-09-23 10:49:00');
INSERT INTO public.loyalty_transactions VALUES (14, 3, 49, 1, 'earned', 2, 33, 'Purchase INV-20260923-0004', NULL, 2, '2026-09-23 11:15:00');
INSERT INTO public.loyalty_transactions VALUES (15, 3, 50, 1, 'earned', 2, 35, 'Purchase INV-20260923-0005', NULL, 2, '2026-09-23 13:30:00');
INSERT INTO public.loyalty_transactions VALUES (16, 3, 57, 1, 'earned', 3, 38, 'Purchase INV-20260924-0005', NULL, 2, '2026-09-24 10:28:00');
INSERT INTO public.loyalty_transactions VALUES (17, 3, 62, 1, 'earned', 12, 50, 'Purchase INV-20260925-0004', NULL, 2, '2026-09-25 09:44:00');
INSERT INTO public.loyalty_transactions VALUES (18, 2, 63, 1, 'earned', 1, 25, 'Purchase INV-20260925-0005', NULL, 2, '2026-09-25 11:23:00');
INSERT INTO public.loyalty_transactions VALUES (19, 2, 65, 1, 'earned', 11, 36, 'Purchase INV-20260925-0007', NULL, 2, '2026-09-25 11:56:00');
INSERT INTO public.loyalty_transactions VALUES (20, 2, 71, 1, 'earned', 9, 45, 'Purchase INV-20260926-0002', NULL, 2, '2026-09-26 05:15:00');
INSERT INTO public.loyalty_transactions VALUES (21, 3, 87, 1, 'earned', 6, 56, 'Purchase INV-20260927-0008', NULL, 2, '2026-09-27 13:50:00');
INSERT INTO public.loyalty_transactions VALUES (22, 3, 94, 1, 'earned', 10, 66, 'Purchase INV-20260928-0006', NULL, 2, '2026-09-28 10:35:00');
INSERT INTO public.loyalty_transactions VALUES (23, 3, 95, 1, 'earned', 41, 107, 'Purchase INV-20260928-0007', NULL, 2, '2026-09-28 11:46:00');
INSERT INTO public.loyalty_transactions VALUES (24, 2, 96, 1, 'earned', 4, 49, 'Purchase INV-20260929-0001', NULL, 1, '2026-09-29 04:22:00');
INSERT INTO public.loyalty_transactions VALUES (25, 3, 100, 1, 'earned', 3, 110, 'Purchase INV-20260929-0005', NULL, 2, '2026-09-29 08:21:00');
INSERT INTO public.loyalty_transactions VALUES (26, 3, 103, 1, 'earned', 9, 119, 'Purchase INV-20260929-0008', NULL, 2, '2026-09-29 15:46:00');
INSERT INTO public.loyalty_transactions VALUES (27, 2, 108, 1, 'earned', 1, 50, 'Purchase INV-20260930-0005', NULL, 2, '2026-09-30 11:45:00');
INSERT INTO public.loyalty_transactions VALUES (28, 3, 110, 1, 'earned', 7, 126, 'Purchase INV-20260930-0007', NULL, 2, '2026-09-30 13:30:00');
INSERT INTO public.loyalty_transactions VALUES (29, 3, 113, 1, 'earned', 6, 132, 'Purchase INV-20261001-0001', NULL, 1, '2026-10-01 06:58:00');
INSERT INTO public.loyalty_transactions VALUES (30, 3, 122, 1, 'earned', 3, 135, 'Purchase INV-20261001-0010', NULL, 2, '2026-10-01 14:10:00');
INSERT INTO public.loyalty_transactions VALUES (31, 3, 127, 1, 'earned', 7, 142, 'Purchase INV-20261002-0005', NULL, 2, '2026-10-02 10:02:00');
INSERT INTO public.loyalty_transactions VALUES (32, 2, 136, 1, 'earned', 3, 53, 'Purchase INV-20261003-0003', NULL, 2, '2026-10-03 07:01:00');
INSERT INTO public.loyalty_transactions VALUES (33, 3, 139, 1, 'earned', 2, 144, 'Purchase INV-20261003-0006', NULL, 2, '2026-10-03 09:57:00');
INSERT INTO public.loyalty_transactions VALUES (34, 3, 144, 1, 'earned', 2, 146, 'Purchase INV-20261004-0002', NULL, 2, '2026-10-04 06:10:00');
INSERT INTO public.loyalty_transactions VALUES (35, 3, 146, 1, 'earned', 1, 147, 'Purchase INV-20261004-0004', NULL, 2, '2026-10-04 06:38:00');
INSERT INTO public.loyalty_transactions VALUES (36, 3, 148, 1, 'earned', 2, 149, 'Purchase INV-20261004-0006', NULL, 2, '2026-10-04 08:49:00');
INSERT INTO public.loyalty_transactions VALUES (37, 2, 149, 1, 'earned', 1, 54, 'Purchase INV-20261004-0007', NULL, 2, '2026-10-04 09:41:00');
INSERT INTO public.loyalty_transactions VALUES (38, 3, 163, 1, 'earned', 2, 151, 'Purchase INV-20261006-0003', NULL, 2, '2026-10-06 08:52:00');
INSERT INTO public.loyalty_transactions VALUES (39, 3, 164, 1, 'earned', 2, 153, 'Purchase INV-20261006-0004', NULL, 2, '2026-10-06 09:17:00');
INSERT INTO public.loyalty_transactions VALUES (40, 3, 168, 1, 'earned', 3, 156, 'Purchase INV-20261006-0008', NULL, 2, '2026-10-06 14:58:00');
INSERT INTO public.loyalty_transactions VALUES (41, 3, 171, 1, 'earned', 5, 161, 'Purchase INV-20261007-0002', NULL, 1, '2026-10-07 08:41:00');
INSERT INTO public.loyalty_transactions VALUES (42, 2, 173, 1, 'earned', 11, 65, 'Purchase INV-20261007-0004', NULL, 2, '2026-10-07 10:12:00');
INSERT INTO public.loyalty_transactions VALUES (43, 3, 174, 1, 'earned', 7, 168, 'Purchase INV-20261007-0005', NULL, 2, '2026-10-07 10:19:00');
INSERT INTO public.loyalty_transactions VALUES (44, 2, 178, 1, 'earned', 8, 73, 'Purchase INV-20261008-0001', NULL, 2, '2026-10-08 04:29:00');
INSERT INTO public.loyalty_transactions VALUES (45, 2, 180, 1, 'earned', 3, 76, 'Purchase INV-20261008-0003', NULL, 2, '2026-10-08 05:20:00');
INSERT INTO public.loyalty_transactions VALUES (46, 3, 181, 1, 'earned', 2, 170, 'Purchase INV-20261008-0004', NULL, 2, '2026-10-08 06:11:00');
INSERT INTO public.loyalty_transactions VALUES (47, 3, 184, 1, 'earned', 2, 172, 'Purchase INV-20261008-0007', NULL, 2, '2026-10-08 11:23:00');
INSERT INTO public.loyalty_transactions VALUES (48, 2, 185, 1, 'earned', 2, 78, 'Purchase INV-20261008-0008', NULL, 2, '2026-10-08 13:45:00');
INSERT INTO public.loyalty_transactions VALUES (49, 3, 193, 1, 'earned', 2, 174, 'Purchase INV-20261009-0005', NULL, 2, '2026-10-09 06:20:00');
INSERT INTO public.loyalty_transactions VALUES (50, 3, 195, 1, 'earned', 2, 176, 'Purchase INV-20261009-0007', NULL, 2, '2026-10-09 08:48:00');
INSERT INTO public.loyalty_transactions VALUES (51, 2, 199, 1, 'earned', 7, 85, 'Purchase INV-20261010-0002', NULL, 2, '2026-10-10 06:54:00');
INSERT INTO public.loyalty_transactions VALUES (52, 2, 202, 1, 'earned', 10, 95, 'Purchase INV-20261010-0005', NULL, 2, '2026-10-10 15:32:00');
INSERT INTO public.loyalty_transactions VALUES (53, 2, 204, 1, 'earned', 4, 99, 'Purchase INV-20261011-0001', NULL, 2, '2026-10-11 06:20:00');
INSERT INTO public.loyalty_transactions VALUES (54, 3, 209, 1, 'earned', 1, 177, 'Purchase INV-20261011-0006', NULL, 2, '2026-10-11 13:07:00');
INSERT INTO public.loyalty_transactions VALUES (55, 2, 215, 1, 'earned', 2, 101, 'Purchase INV-20261012-0004', NULL, 2, '2026-10-12 12:09:00');
INSERT INTO public.loyalty_transactions VALUES (56, 3, 217, 1, 'earned', 5, 182, 'Purchase INV-20261012-0006', NULL, 2, '2026-10-12 13:10:00');
INSERT INTO public.loyalty_transactions VALUES (57, 2, 221, 1, 'earned', 6, 107, 'Purchase INV-20261013-0002', NULL, 1, '2026-10-13 07:13:00');
INSERT INTO public.loyalty_transactions VALUES (58, 3, 222, 1, 'earned', 2, 184, 'Purchase INV-20261013-0003', NULL, 2, '2026-10-13 07:48:00');
INSERT INTO public.loyalty_transactions VALUES (59, 2, 224, 1, 'earned', 6, 113, 'Purchase INV-20261013-0005', NULL, 2, '2026-10-13 11:37:00');
INSERT INTO public.loyalty_transactions VALUES (60, 2, 229, 1, 'earned', 3, 116, 'Purchase INV-20261013-0010', NULL, 2, '2026-10-13 14:56:00');
INSERT INTO public.loyalty_transactions VALUES (61, 2, 234, 1, 'earned', 13, 129, 'Purchase INV-20261014-0004', NULL, 1, '2026-10-14 10:19:00');
INSERT INTO public.loyalty_transactions VALUES (62, 2, 247, 1, 'earned', 5, 134, 'Purchase INV-20261015-0008', NULL, 2, '2026-10-15 13:38:00');
INSERT INTO public.loyalty_transactions VALUES (63, 3, 249, 1, 'earned', 1, 185, 'Purchase INV-20261016-0001', NULL, 2, '2026-10-16 04:30:00');
INSERT INTO public.loyalty_transactions VALUES (64, 3, 251, 1, 'earned', 2, 187, 'Purchase INV-20261016-0003', NULL, 2, '2026-10-16 07:32:00');
INSERT INTO public.loyalty_transactions VALUES (65, 2, 252, 1, 'earned', 3, 137, 'Purchase INV-20261016-0004', NULL, 2, '2026-10-16 08:34:00');
INSERT INTO public.loyalty_transactions VALUES (66, 2, 262, 1, 'earned', 1, 138, 'Purchase INV-20261017-0004', NULL, 2, '2026-10-17 09:07:00');
INSERT INTO public.loyalty_transactions VALUES (67, 2, 263, 1, 'earned', 11, 149, 'Purchase INV-20261017-0005', NULL, 2, '2026-10-17 09:26:00');
INSERT INTO public.loyalty_transactions VALUES (68, 3, 264, 1, 'earned', 2, 189, 'Purchase INV-20261017-0006', NULL, 2, '2026-10-17 09:33:00');
INSERT INTO public.loyalty_transactions VALUES (69, 3, 266, 1, 'earned', 7, 196, 'Purchase INV-20261017-0008', NULL, 2, '2026-10-17 11:30:00');
INSERT INTO public.loyalty_transactions VALUES (70, 2, 268, 1, 'earned', 2, 151, 'Purchase INV-20261018-0001', NULL, 2, '2026-10-18 05:58:00');
INSERT INTO public.loyalty_transactions VALUES (71, 3, 273, 1, 'earned', 6, 202, 'Purchase INV-20261018-0006', NULL, 2, '2026-10-18 10:23:00');
INSERT INTO public.loyalty_transactions VALUES (72, 3, 275, 1, 'earned', 7, 209, 'Purchase INV-20261019-0001', NULL, 2, '2026-10-19 05:56:00');
INSERT INTO public.loyalty_transactions VALUES (73, 2, 276, 1, 'earned', 13, 164, 'Purchase INV-20261019-0002', NULL, 2, '2026-10-19 11:13:00');
INSERT INTO public.loyalty_transactions VALUES (74, 2, 279, 1, 'earned', 6, 170, 'Purchase INV-20261019-0005', NULL, 2, '2026-10-19 14:32:00');
INSERT INTO public.loyalty_transactions VALUES (75, 2, 285, 1, 'earned', 5, 175, 'Purchase INV-20261020-0003', NULL, 2, '2026-10-20 08:13:00');
INSERT INTO public.loyalty_transactions VALUES (76, 3, 292, 1, 'earned', 8, 217, 'Purchase INV-20261020-0010', NULL, 2, '2026-10-20 15:11:00');
INSERT INTO public.loyalty_transactions VALUES (77, 2, 298, 1, 'earned', 1, 176, 'Purchase INV-20261021-0005', NULL, 2, '2026-10-21 10:20:00');
INSERT INTO public.loyalty_transactions VALUES (78, 2, 305, 1, 'earned', 9, 185, 'Purchase INV-20261022-0004', NULL, 2, '2026-10-22 05:55:00');
INSERT INTO public.loyalty_transactions VALUES (79, 2, 309, 1, 'earned', 2, 187, 'Purchase INV-20261022-0008', NULL, 2, '2026-10-22 10:47:00');
INSERT INTO public.loyalty_transactions VALUES (80, 2, 311, 1, 'earned', 14, 201, 'Purchase INV-20261022-0010', NULL, 2, '2026-10-22 15:58:00');
INSERT INTO public.loyalty_transactions VALUES (81, 2, 316, 1, 'earned', 6, 207, 'Purchase INV-20261023-0005', NULL, 2, '2026-10-23 07:58:00');
INSERT INTO public.loyalty_transactions VALUES (82, 2, 317, 1, 'earned', 6, 213, 'Purchase INV-20261023-0006', NULL, 2, '2026-10-23 08:14:00');
INSERT INTO public.loyalty_transactions VALUES (83, 3, 329, 1, 'earned', 3, 220, 'Purchase INV-20261024-0007', NULL, 1, '2026-10-24 15:33:00');
INSERT INTO public.loyalty_transactions VALUES (84, 3, 331, 1, 'earned', 2, 222, 'Purchase INV-20261025-0001', NULL, 2, '2026-10-25 04:30:00');
INSERT INTO public.loyalty_transactions VALUES (85, 2, 332, 1, 'earned', 3, 216, 'Purchase INV-20261025-0002', NULL, 2, '2026-10-25 06:20:00');
INSERT INTO public.loyalty_transactions VALUES (86, 3, 341, 1, 'earned', 6, 228, 'Purchase INV-20261026-0003', NULL, 2, '2026-10-26 07:48:00');
INSERT INTO public.loyalty_transactions VALUES (87, 2, 346, 1, 'earned', 5, 221, 'Purchase INV-20261026-0008', NULL, 2, '2026-10-26 14:54:00');
INSERT INTO public.loyalty_transactions VALUES (88, 2, 347, 1, 'earned', 10, 231, 'Purchase INV-20261027-0001', NULL, 2, '2026-10-27 04:31:00');
INSERT INTO public.loyalty_transactions VALUES (89, 3, 351, 1, 'earned', 1, 229, 'Purchase INV-20261027-0005', NULL, 2, '2026-10-27 06:46:00');
INSERT INTO public.loyalty_transactions VALUES (90, 3, 357, 1, 'earned', 6, 235, 'Purchase INV-20261028-0002', NULL, 2, '2026-10-28 05:20:00');
INSERT INTO public.loyalty_transactions VALUES (91, 2, 366, 1, 'earned', 5, 236, 'Purchase INV-20261029-0002', NULL, 2, '2026-10-29 06:17:00');
INSERT INTO public.loyalty_transactions VALUES (92, 3, 368, 1, 'earned', 2, 237, 'Purchase INV-20261029-0004', NULL, 1, '2026-10-29 06:57:00');
INSERT INTO public.loyalty_transactions VALUES (93, 3, 371, 1, 'earned', 6, 243, 'Purchase INV-20261029-0007', NULL, 1, '2026-10-29 12:16:00');
INSERT INTO public.loyalty_transactions VALUES (94, 3, 373, 1, 'earned', 43, 286, 'Purchase INV-20261029-0009', NULL, 2, '2026-10-29 14:08:00');
INSERT INTO public.loyalty_transactions VALUES (95, 3, 374, 1, 'earned', 2, 288, 'Purchase INV-20261030-0001', NULL, 2, '2026-10-30 04:58:00');
INSERT INTO public.loyalty_transactions VALUES (96, 2, 377, 1, 'earned', 5, 241, 'Purchase INV-20261030-0004', NULL, 2, '2026-10-30 11:08:00');
INSERT INTO public.loyalty_transactions VALUES (97, 2, 379, 1, 'earned', 6, 247, 'Purchase INV-20261030-0006', NULL, 2, '2026-10-30 15:11:00');
INSERT INTO public.loyalty_transactions VALUES (98, 2, 384, 1, 'earned', 2, 249, 'Purchase INV-20261031-0003', NULL, 2, '2026-10-31 05:22:00');
INSERT INTO public.loyalty_transactions VALUES (99, 3, 385, 1, 'earned', 3, 291, 'Purchase INV-20261031-0004', NULL, 2, '2026-10-31 07:19:00');
INSERT INTO public.loyalty_transactions VALUES (100, 2, 394, 1, 'earned', 3, 252, 'Purchase INV-20261101-0006', NULL, 2, '2026-11-01 11:10:00');
INSERT INTO public.loyalty_transactions VALUES (101, 3, 401, 1, 'earned', 5, 296, 'Purchase INV-20261102-0003', NULL, 1, '2026-11-02 07:05:00');
INSERT INTO public.loyalty_transactions VALUES (102, 3, 406, 1, 'earned', 3, 299, 'Purchase INV-20261102-0008', NULL, 2, '2026-11-02 15:46:00');
INSERT INTO public.loyalty_transactions VALUES (103, 3, 411, 1, 'earned', 3, 302, 'Purchase INV-20261103-0005', NULL, 1, '2026-11-03 11:43:00');
INSERT INTO public.loyalty_transactions VALUES (104, 3, 412, 1, 'earned', 3, 305, 'Purchase INV-20261103-0006', NULL, 2, '2026-11-03 11:45:00');
INSERT INTO public.loyalty_transactions VALUES (105, 2, 413, 1, 'earned', 2, 254, 'Purchase INV-20261103-0007', NULL, 2, '2026-11-03 14:18:00');
INSERT INTO public.loyalty_transactions VALUES (106, 2, 418, 1, 'earned', 4, 258, 'Purchase INV-20261104-0003', NULL, 2, '2026-11-04 07:25:00');
INSERT INTO public.loyalty_transactions VALUES (107, 2, 420, 1, 'earned', 4, 262, 'Purchase INV-20261104-0005', NULL, 2, '2026-11-04 11:08:00');
INSERT INTO public.loyalty_transactions VALUES (108, 3, 422, 1, 'earned', 2, 307, 'Purchase INV-20261104-0007', NULL, 2, '2026-11-04 15:30:00');
INSERT INTO public.loyalty_transactions VALUES (109, 2, 433, 1, 'earned', 38, 300, 'Purchase INV-20261105-0010', NULL, 2, '2026-11-05 13:34:00');
INSERT INTO public.loyalty_transactions VALUES (110, 2, 434, 1, 'earned', 2, 302, 'Purchase INV-20261105-0011', NULL, 2, '2026-11-05 14:48:00');
INSERT INTO public.loyalty_transactions VALUES (111, 2, 440, 1, 'earned', 1, 303, 'Purchase INV-20261106-0005', NULL, 2, '2026-11-06 13:07:00');
INSERT INTO public.loyalty_transactions VALUES (112, 3, 442, 1, 'earned', 2, 309, 'Purchase INV-20261106-0007', NULL, 2, '2026-11-06 13:31:00');
INSERT INTO public.loyalty_transactions VALUES (113, 3, 443, 1, 'earned', 9, 318, 'Purchase INV-20261106-0008', NULL, 2, '2026-11-06 14:21:00');
INSERT INTO public.loyalty_transactions VALUES (114, 2, 444, 1, 'earned', 6, 309, 'Purchase INV-20261106-0009', NULL, 2, '2026-11-06 14:49:00');
INSERT INTO public.loyalty_transactions VALUES (115, 3, 446, 1, 'earned', 4, 322, 'Purchase INV-20261107-0001', NULL, 1, '2026-11-07 05:17:00');
INSERT INTO public.loyalty_transactions VALUES (116, 2, 451, 1, 'earned', 2, 311, 'Purchase INV-20261107-0006', NULL, 2, '2026-11-07 10:08:00');
INSERT INTO public.loyalty_transactions VALUES (117, 3, 467, 1, 'earned', 9, 331, 'Purchase INV-20261109-0007', NULL, 2, '2026-11-09 14:21:00');
INSERT INTO public.loyalty_transactions VALUES (118, 3, 472, 1, 'earned', 5, 336, 'Purchase INV-20261110-0004', NULL, 2, '2026-11-10 10:47:00');
INSERT INTO public.loyalty_transactions VALUES (119, 2, 474, 1, 'earned', 6, 317, 'Purchase INV-20261110-0006', NULL, 2, '2026-11-10 13:23:00');
INSERT INTO public.loyalty_transactions VALUES (120, 2, 475, 1, 'earned', 4, 321, 'Purchase INV-20261110-0007', NULL, 2, '2026-11-10 14:26:00');
INSERT INTO public.loyalty_transactions VALUES (121, 3, 477, 1, 'earned', 5, 341, 'Purchase INV-20261111-0001', NULL, 2, '2026-11-11 05:09:00');
INSERT INTO public.loyalty_transactions VALUES (122, 3, 487, 1, 'earned', 1, 342, 'Purchase INV-20261112-0002', NULL, 2, '2026-11-12 05:42:00');
INSERT INTO public.loyalty_transactions VALUES (123, 2, 492, 1, 'earned', 1, 322, 'Purchase INV-20261112-0007', NULL, 2, '2026-11-12 11:48:00');
INSERT INTO public.loyalty_transactions VALUES (124, 2, 496, 1, 'earned', 6, 328, 'Purchase INV-20261113-0003', NULL, 2, '2026-11-13 06:04:00');
INSERT INTO public.loyalty_transactions VALUES (125, 2, 498, 1, 'earned', 2, 330, 'Purchase INV-20261113-0005', NULL, 2, '2026-11-13 08:51:00');
INSERT INTO public.loyalty_transactions VALUES (126, 2, 501, 1, 'earned', 4, 334, 'Purchase INV-20261114-0001', NULL, 2, '2026-11-14 06:18:00');
INSERT INTO public.loyalty_transactions VALUES (127, 3, 506, 1, 'earned', 3, 345, 'Purchase INV-20261114-0006', NULL, 2, '2026-11-14 12:07:00');
INSERT INTO public.loyalty_transactions VALUES (128, 3, 511, 1, 'earned', 2, 347, 'Purchase INV-20261115-0004', NULL, 2, '2026-11-15 08:16:00');
INSERT INTO public.loyalty_transactions VALUES (129, 3, 513, 1, 'earned', 7, 354, 'Purchase INV-20261115-0006', NULL, 1, '2026-11-15 10:20:00');
INSERT INTO public.loyalty_transactions VALUES (130, 2, 515, 1, 'earned', 3, 337, 'Purchase INV-20261115-0008', NULL, 2, '2026-11-15 14:32:00');
INSERT INTO public.loyalty_transactions VALUES (131, 2, 520, 1, 'earned', 4, 341, 'Purchase INV-20261116-0005', NULL, 2, '2026-11-16 11:44:00');
INSERT INTO public.loyalty_transactions VALUES (132, 2, 526, 1, 'earned', 6, 347, 'Purchase INV-20261117-0002', NULL, 2, '2026-11-17 07:14:00');
INSERT INTO public.loyalty_transactions VALUES (133, 3, 533, 1, 'earned', 2, 356, 'Purchase INV-20261117-0009', NULL, 2, '2026-11-17 15:11:00');
INSERT INTO public.loyalty_transactions VALUES (134, 2, 534, 1, 'earned', 9, 356, 'Purchase INV-20261117-0010', NULL, 2, '2026-11-17 15:30:00');
INSERT INTO public.loyalty_transactions VALUES (135, 3, 536, 1, 'earned', 1, 357, 'Purchase INV-20261118-0002', NULL, 2, '2026-11-18 05:19:00');
INSERT INTO public.loyalty_transactions VALUES (136, 3, 544, 1, 'earned', 1, 358, 'Purchase INV-20261119-0001', NULL, 2, '2026-11-19 06:39:00');
INSERT INTO public.loyalty_transactions VALUES (137, 3, 547, 1, 'earned', 4, 362, 'Purchase INV-20261119-0004', NULL, 2, '2026-11-19 14:35:00');
INSERT INTO public.loyalty_transactions VALUES (138, 2, 554, 1, 'earned', 2, 358, 'Purchase INV-20261120-0003', NULL, 2, '2026-11-20 06:21:00');
INSERT INTO public.loyalty_transactions VALUES (139, 2, 555, 1, 'earned', 1, 359, 'Purchase INV-20261120-0004', NULL, 2, '2026-11-20 09:41:00');
INSERT INTO public.loyalty_transactions VALUES (140, 2, 564, 1, 'earned', 5, 364, 'Purchase INV-20261121-0004', NULL, 2, '2026-11-21 09:20:00');
INSERT INTO public.loyalty_transactions VALUES (141, 2, 569, 1, 'earned', 1, 365, 'Purchase INV-20261122-0001', NULL, 2, '2026-11-22 06:06:00');
INSERT INTO public.loyalty_transactions VALUES (142, 2, 579, 1, 'earned', 4, 369, 'Purchase INV-20261123-0002', NULL, 1, '2026-11-23 05:51:00');
INSERT INTO public.loyalty_transactions VALUES (143, 2, 594, 1, 'earned', 2, 371, 'Purchase INV-20261124-0008', NULL, 2, '2026-11-24 12:53:00');
INSERT INTO public.loyalty_transactions VALUES (144, 2, 604, 1, 'earned', 6, 377, 'Purchase INV-20261126-0002', NULL, 2, '2026-11-26 09:35:00');
INSERT INTO public.loyalty_transactions VALUES (145, 3, 608, 1, 'earned', 6, 368, 'Purchase INV-20261126-0006', NULL, 2, '2026-11-26 12:40:00');
INSERT INTO public.loyalty_transactions VALUES (146, 3, 613, 1, 'earned', 4, 372, 'Purchase INV-20261127-0003', NULL, 2, '2026-11-27 07:12:00');
INSERT INTO public.loyalty_transactions VALUES (147, 2, 615, 1, 'earned', 1, 378, 'Purchase INV-20261127-0005', NULL, 1, '2026-11-27 08:55:00');
INSERT INTO public.loyalty_transactions VALUES (148, 3, 621, 1, 'earned', 2, 374, 'Purchase INV-20261128-0002', NULL, 2, '2026-11-28 11:11:00');
INSERT INTO public.loyalty_transactions VALUES (149, 2, 623, 1, 'earned', 4, 382, 'Purchase INV-20261128-0004', NULL, 2, '2026-11-28 13:37:00');
INSERT INTO public.loyalty_transactions VALUES (150, 3, 625, 1, 'earned', 2, 376, 'Purchase INV-20261128-0006', NULL, 2, '2026-11-28 14:30:00');
INSERT INTO public.loyalty_transactions VALUES (151, 3, 626, 1, 'earned', 2, 378, 'Purchase INV-20261128-0007', NULL, 1, '2026-11-28 15:12:00');
INSERT INTO public.loyalty_transactions VALUES (152, 3, 627, 1, 'earned', 5, 383, 'Purchase INV-20261129-0001', NULL, 2, '2026-11-29 04:12:00');
INSERT INTO public.loyalty_transactions VALUES (153, 2, 629, 1, 'earned', 6, 388, 'Purchase INV-20261129-0003', NULL, 2, '2026-11-29 05:39:00');
INSERT INTO public.loyalty_transactions VALUES (154, 3, 630, 1, 'earned', 6, 389, 'Purchase INV-20261129-0004', NULL, 2, '2026-11-29 09:43:00');
INSERT INTO public.loyalty_transactions VALUES (155, 2, 632, 1, 'earned', 4, 392, 'Purchase INV-20261129-0006', NULL, 2, '2026-11-29 11:52:00');
INSERT INTO public.loyalty_transactions VALUES (156, 2, 633, 1, 'earned', 2, 394, 'Purchase INV-20261129-0007', NULL, 2, '2026-11-29 12:52:00');
INSERT INTO public.loyalty_transactions VALUES (157, 2, 634, 1, 'earned', 2, 396, 'Purchase INV-20261129-0008', NULL, 1, '2026-11-29 14:13:00');
INSERT INTO public.loyalty_transactions VALUES (158, 3, 638, 1, 'earned', 6, 395, 'Purchase INV-20261130-0002', NULL, 2, '2026-11-30 05:51:00');
INSERT INTO public.loyalty_transactions VALUES (159, 3, 647, 1, 'earned', 2, 397, 'Purchase INV-20261201-0003', NULL, 1, '2026-12-01 05:56:00');
INSERT INTO public.loyalty_transactions VALUES (160, 2, 648, 1, 'earned', 6, 402, 'Purchase INV-20261201-0004', NULL, 2, '2026-12-01 06:01:00');
INSERT INTO public.loyalty_transactions VALUES (161, 3, 650, 1, 'earned', 2, 399, 'Purchase INV-20261201-0006', NULL, 2, '2026-12-01 11:16:00');
INSERT INTO public.loyalty_transactions VALUES (162, 3, 651, 1, 'earned', 8, 407, 'Purchase INV-20261201-0007', NULL, 2, '2026-12-01 11:47:00');
INSERT INTO public.loyalty_transactions VALUES (163, 3, 665, 1, 'earned', 7, 414, 'Purchase INV-20261203-0002', NULL, 1, '2026-12-03 07:41:00');
INSERT INTO public.loyalty_transactions VALUES (164, 3, 670, 1, 'earned', 6, 420, 'Purchase INV-20261203-0007', NULL, 2, '2026-12-03 13:51:00');
INSERT INTO public.loyalty_transactions VALUES (165, 2, 674, 1, 'earned', 2, 404, 'Purchase INV-20261204-0004', NULL, 2, '2026-12-04 06:59:00');
INSERT INTO public.loyalty_transactions VALUES (166, 2, 679, 1, 'earned', 6, 410, 'Purchase INV-20261204-0009', NULL, 2, '2026-12-04 12:01:00');
INSERT INTO public.loyalty_transactions VALUES (167, 2, 681, 1, 'earned', 39, 449, 'Purchase INV-20261204-0011', NULL, 2, '2026-12-04 14:35:00');
INSERT INTO public.loyalty_transactions VALUES (168, 3, 685, 1, 'earned', 2, 422, 'Purchase INV-20261205-0003', NULL, 2, '2026-12-05 07:06:00');
INSERT INTO public.loyalty_transactions VALUES (169, 2, 693, 1, 'earned', 3, 452, 'Purchase INV-20261206-0004', NULL, 2, '2026-12-06 08:55:00');
INSERT INTO public.loyalty_transactions VALUES (170, 3, 709, 1, 'earned', 2, 424, 'Purchase INV-20261208-0004', NULL, 1, '2026-12-08 11:15:00');
INSERT INTO public.loyalty_transactions VALUES (171, 3, 727, 1, 'earned', 6, 430, 'Purchase INV-20261210-0007', NULL, 2, '2026-12-10 15:16:00');
INSERT INTO public.loyalty_transactions VALUES (172, 3, 731, 1, 'earned', 8, 438, 'Purchase INV-20261211-0003', NULL, 2, '2026-12-11 09:30:00');
INSERT INTO public.loyalty_transactions VALUES (173, 2, 739, 1, 'earned', 2, 454, 'Purchase INV-20261212-0002', NULL, 2, '2026-12-12 08:01:00');
INSERT INTO public.loyalty_transactions VALUES (174, 3, 740, 1, 'earned', 1, 439, 'Purchase INV-20261212-0003', NULL, 2, '2026-12-12 09:21:00');
INSERT INTO public.loyalty_transactions VALUES (175, 3, 743, 1, 'earned', 2, 441, 'Purchase INV-20261212-0006', NULL, 1, '2026-12-12 11:25:00');
INSERT INTO public.loyalty_transactions VALUES (176, 3, 749, 1, 'earned', 3, 444, 'Purchase INV-20261213-0001', NULL, 2, '2026-12-13 05:32:00');
INSERT INTO public.loyalty_transactions VALUES (177, 3, 750, 1, 'earned', 3, 447, 'Purchase INV-20261213-0002', NULL, 2, '2026-12-13 08:40:00');
INSERT INTO public.loyalty_transactions VALUES (178, 3, 751, 1, 'earned', 7, 454, 'Purchase INV-20261213-0003', NULL, 2, '2026-12-13 09:40:00');
INSERT INTO public.loyalty_transactions VALUES (179, 3, 752, 1, 'earned', 3, 457, 'Purchase INV-20261213-0004', NULL, 2, '2026-12-13 11:29:00');
INSERT INTO public.loyalty_transactions VALUES (180, 2, 763, 1, 'earned', 2, 456, 'Purchase INV-20261214-0007', NULL, 1, '2026-12-14 11:53:00');
INSERT INTO public.loyalty_transactions VALUES (181, 2, 765, 1, 'earned', 3, 459, 'Purchase INV-20261215-0001', NULL, 2, '2026-12-15 06:15:00');
INSERT INTO public.loyalty_transactions VALUES (182, 2, 767, 1, 'earned', 9, 468, 'Purchase INV-20261215-0003', NULL, 2, '2026-12-15 09:09:00');
INSERT INTO public.loyalty_transactions VALUES (183, 2, 771, 1, 'earned', 4, 472, 'Purchase INV-20261215-0007', NULL, 2, '2026-12-15 13:29:00');
INSERT INTO public.loyalty_transactions VALUES (184, 2, 773, 1, 'earned', 3, 475, 'Purchase INV-20261216-0001', NULL, 2, '2026-12-16 04:26:00');
INSERT INTO public.loyalty_transactions VALUES (185, 3, 775, 1, 'earned', 3, 460, 'Purchase INV-20261216-0003', NULL, 2, '2026-12-16 06:03:00');
INSERT INTO public.loyalty_transactions VALUES (186, 3, 777, 1, 'earned', 1, 461, 'Purchase INV-20261216-0005', NULL, 2, '2026-12-16 07:36:00');
INSERT INTO public.loyalty_transactions VALUES (187, 3, 778, 1, 'earned', 34, 495, 'Purchase INV-20261216-0006', NULL, 1, '2026-12-16 08:05:00');
INSERT INTO public.loyalty_transactions VALUES (188, 2, 784, 2, 'earned', 4, 479, 'Purchase INV-20260918-0009', NULL, 1, '2026-09-18 05:45:00');
INSERT INTO public.loyalty_transactions VALUES (189, 2, 788, 2, 'earned', 5, 484, 'Purchase INV-20260918-0013', NULL, 1, '2026-09-18 12:20:00');
INSERT INTO public.loyalty_transactions VALUES (190, 2, 799, 2, 'earned', 2, 486, 'Purchase INV-20260919-0015', NULL, 1, '2026-09-19 11:05:00');
INSERT INTO public.loyalty_transactions VALUES (191, 3, 804, 2, 'earned', 6, 501, 'Purchase INV-20260920-0013', NULL, 1, '2026-09-20 14:28:00');
INSERT INTO public.loyalty_transactions VALUES (192, 3, 809, 2, 'earned', 4, 505, 'Purchase INV-20260921-0017', NULL, 1, '2026-09-21 10:37:00');
INSERT INTO public.loyalty_transactions VALUES (193, 2, 811, 2, 'earned', 1, 487, 'Purchase INV-20260921-0019', NULL, 1, '2026-09-21 11:37:00');
INSERT INTO public.loyalty_transactions VALUES (194, 2, 812, 2, 'earned', 11, 498, 'Purchase INV-20260921-0020', NULL, 1, '2026-09-21 15:08:00');
INSERT INTO public.loyalty_transactions VALUES (195, 3, 815, 2, 'earned', 6, 511, 'Purchase INV-20260922-0011', NULL, 1, '2026-09-22 08:25:00');
INSERT INTO public.loyalty_transactions VALUES (196, 3, 818, 2, 'earned', 1, 512, 'Purchase INV-20260922-0014', NULL, 1, '2026-09-22 11:49:00');
INSERT INTO public.loyalty_transactions VALUES (197, 3, 834, 2, 'earned', 5, 517, 'Purchase INV-20260924-0013', NULL, 1, '2026-09-24 14:43:00');
INSERT INTO public.loyalty_transactions VALUES (198, 2, 835, 2, 'earned', 4, 502, 'Purchase INV-20260925-0012', NULL, 1, '2026-09-25 04:14:00');
INSERT INTO public.loyalty_transactions VALUES (199, 2, 837, 2, 'earned', 8, 510, 'Purchase INV-20260925-0014', NULL, 1, '2026-09-25 06:47:00');
INSERT INTO public.loyalty_transactions VALUES (200, 2, 844, 2, 'earned', 2, 512, 'Purchase INV-20260926-0014', NULL, 1, '2026-09-26 11:47:00');
INSERT INTO public.loyalty_transactions VALUES (201, 2, 845, 2, 'earned', 4, 516, 'Purchase INV-20260926-0015', NULL, 1, '2026-09-26 12:45:00');
INSERT INTO public.loyalty_transactions VALUES (202, 2, 848, 2, 'earned', 1, 517, 'Purchase INV-20260926-0018', NULL, 1, '2026-09-26 15:15:00');
INSERT INTO public.loyalty_transactions VALUES (203, 2, 849, 2, 'earned', 2, 519, 'Purchase INV-20260926-0019', NULL, 1, '2026-09-26 15:42:00');
INSERT INTO public.loyalty_transactions VALUES (204, 2, 858, 2, 'earned', 14, 533, 'Purchase INV-20260928-0008', NULL, 1, '2026-09-28 04:29:00');
INSERT INTO public.loyalty_transactions VALUES (205, 2, 859, 2, 'earned', 4, 537, 'Purchase INV-20260928-0009', NULL, 1, '2026-09-28 05:22:00');
INSERT INTO public.loyalty_transactions VALUES (206, 3, 861, 2, 'earned', 8, 525, 'Purchase INV-20260928-0011', NULL, 1, '2026-09-28 12:43:00');
INSERT INTO public.loyalty_transactions VALUES (207, 2, 865, 2, 'earned', 4, 541, 'Purchase INV-20260928-0015', NULL, 1, '2026-09-28 15:08:00');
INSERT INTO public.loyalty_transactions VALUES (208, 2, 868, 2, 'earned', 4, 545, 'Purchase INV-20260929-0011', NULL, 1, '2026-09-29 06:10:00');
INSERT INTO public.loyalty_transactions VALUES (209, 3, 869, 2, 'earned', 8, 533, 'Purchase INV-20260929-0012', NULL, 1, '2026-09-29 11:22:00');
INSERT INTO public.loyalty_transactions VALUES (210, 2, 873, 2, 'earned', 8, 553, 'Purchase INV-20260930-0010', NULL, 1, '2026-09-30 05:23:00');
INSERT INTO public.loyalty_transactions VALUES (211, 2, 874, 2, 'earned', 9, 562, 'Purchase INV-20260930-0011', NULL, 1, '2026-09-30 07:52:00');
INSERT INTO public.loyalty_transactions VALUES (212, 2, 875, 2, 'earned', 8, 570, 'Purchase INV-20260930-0012', NULL, 1, '2026-09-30 08:45:00');
INSERT INTO public.loyalty_transactions VALUES (213, 2, 879, 2, 'earned', 8, 578, 'Purchase INV-20261001-0011', NULL, 1, '2026-10-01 04:32:00');
INSERT INTO public.loyalty_transactions VALUES (214, 2, 883, 2, 'earned', 3, 581, 'Purchase INV-20261001-0015', NULL, 1, '2026-10-01 07:08:00');
INSERT INTO public.loyalty_transactions VALUES (215, 3, 885, 2, 'earned', 4, 537, 'Purchase INV-20261001-0017', NULL, 1, '2026-10-01 10:29:00');
INSERT INTO public.loyalty_transactions VALUES (216, 3, 890, 2, 'earned', 6, 543, 'Purchase INV-20261002-0016', NULL, 1, '2026-10-02 11:51:00');
INSERT INTO public.loyalty_transactions VALUES (217, 3, 892, 2, 'earned', 1, 544, 'Purchase INV-20261002-0018', NULL, 1, '2026-10-02 12:28:00');
INSERT INTO public.loyalty_transactions VALUES (218, 3, 894, 2, 'earned', 2, 546, 'Purchase INV-20261003-0010', NULL, 1, '2026-10-03 05:44:00');
INSERT INTO public.loyalty_transactions VALUES (219, 3, 895, 2, 'earned', 2, 548, 'Purchase INV-20261003-0011', NULL, 1, '2026-10-03 07:14:00');
INSERT INTO public.loyalty_transactions VALUES (220, 3, 905, 2, 'earned', 3, 551, 'Purchase INV-20261004-0014', NULL, 1, '2026-10-04 11:04:00');
INSERT INTO public.loyalty_transactions VALUES (221, 2, 907, 2, 'earned', 4, 585, 'Purchase INV-20261004-0016', NULL, 1, '2026-10-04 14:59:00');
INSERT INTO public.loyalty_transactions VALUES (222, 3, 911, 2, 'earned', 2, 553, 'Purchase INV-20261005-0010', NULL, 1, '2026-10-05 04:42:00');
INSERT INTO public.loyalty_transactions VALUES (223, 2, 912, 2, 'earned', 4, 589, 'Purchase INV-20261005-0011', NULL, 1, '2026-10-05 06:06:00');
INSERT INTO public.loyalty_transactions VALUES (224, 3, 915, 2, 'earned', 10, 563, 'Purchase INV-20261005-0014', NULL, 1, '2026-10-05 13:23:00');
INSERT INTO public.loyalty_transactions VALUES (225, 3, 926, 2, 'earned', 3, 566, 'Purchase INV-20261007-0010', NULL, 1, '2026-10-07 06:42:00');
INSERT INTO public.loyalty_transactions VALUES (226, 2, 932, 2, 'earned', 3, 592, 'Purchase INV-20261008-0013', NULL, 1, '2026-10-08 05:47:00');
INSERT INTO public.loyalty_transactions VALUES (227, 2, 934, 2, 'earned', 6, 598, 'Purchase INV-20261008-0015', NULL, 1, '2026-10-08 11:56:00');
INSERT INTO public.loyalty_transactions VALUES (228, 2, 940, 2, 'earned', 2, 600, 'Purchase INV-20261009-0012', NULL, 1, '2026-10-09 06:21:00');
INSERT INTO public.loyalty_transactions VALUES (229, 2, 943, 2, 'earned', 5, 605, 'Purchase INV-20261009-0015', NULL, 1, '2026-10-09 09:53:00');
INSERT INTO public.loyalty_transactions VALUES (230, 3, 947, 2, 'earned', 4, 570, 'Purchase INV-20261009-0019', NULL, 1, '2026-10-09 14:49:00');
INSERT INTO public.loyalty_transactions VALUES (231, 2, 949, 2, 'earned', 2, 607, 'Purchase INV-20261010-0008', NULL, 1, '2026-10-10 05:28:00');
INSERT INTO public.loyalty_transactions VALUES (232, 2, 952, 2, 'earned', 6, 613, 'Purchase INV-20261010-0011', NULL, 1, '2026-10-10 08:50:00');
INSERT INTO public.loyalty_transactions VALUES (233, 3, 953, 2, 'earned', 2, 572, 'Purchase INV-20261010-0012', NULL, 1, '2026-10-10 12:26:00');
INSERT INTO public.loyalty_transactions VALUES (234, 2, 955, 2, 'earned', 6, 619, 'Purchase INV-20261011-0009', NULL, 1, '2026-10-11 06:31:00');
INSERT INTO public.loyalty_transactions VALUES (235, 2, 956, 2, 'earned', 2, 621, 'Purchase INV-20261011-0010', NULL, 1, '2026-10-11 06:39:00');
INSERT INTO public.loyalty_transactions VALUES (236, 3, 960, 2, 'earned', 3, 575, 'Purchase INV-20261011-0014', NULL, 1, '2026-10-11 09:08:00');
INSERT INTO public.loyalty_transactions VALUES (237, 3, 964, 2, 'earned', 2, 577, 'Purchase INV-20261012-0011', NULL, 1, '2026-10-12 12:51:00');
INSERT INTO public.loyalty_transactions VALUES (238, 3, 966, 2, 'earned', 6, 583, 'Purchase INV-20261012-0013', NULL, 1, '2026-10-12 14:44:00');
INSERT INTO public.loyalty_transactions VALUES (239, 2, 968, 2, 'earned', 6, 627, 'Purchase INV-20261013-0012', NULL, 1, '2026-10-13 05:51:00');
INSERT INTO public.loyalty_transactions VALUES (240, 2, 969, 2, 'earned', 4, 631, 'Purchase INV-20261013-0013', NULL, 1, '2026-10-13 06:29:00');
INSERT INTO public.loyalty_transactions VALUES (241, 3, 971, 2, 'earned', 8, 591, 'Purchase INV-20261013-0015', NULL, 1, '2026-10-13 11:59:00');
INSERT INTO public.loyalty_transactions VALUES (242, 3, 972, 2, 'earned', 1, 592, 'Purchase INV-20261013-0016', NULL, 1, '2026-10-13 12:00:00');
INSERT INTO public.loyalty_transactions VALUES (243, 3, 976, 2, 'earned', 2, 594, 'Purchase INV-20261014-0011', NULL, 1, '2026-10-14 07:33:00');
INSERT INTO public.loyalty_transactions VALUES (244, 3, 984, 2, 'earned', 2, 596, 'Purchase INV-20261015-0011', NULL, 1, '2026-10-15 08:56:00');
INSERT INTO public.loyalty_transactions VALUES (245, 2, 985, 2, 'earned', 38, 669, 'Purchase INV-20261015-0012', NULL, 1, '2026-10-15 09:06:00');
INSERT INTO public.loyalty_transactions VALUES (246, 3, 989, 2, 'earned', 7, 603, 'Purchase INV-20261015-0016', NULL, 1, '2026-10-15 12:35:00');
INSERT INTO public.loyalty_transactions VALUES (247, 2, 993, 2, 'earned', 11, 680, 'Purchase INV-20261016-0012', NULL, 1, '2026-10-16 07:37:00');
INSERT INTO public.loyalty_transactions VALUES (248, 2, 998, 2, 'earned', 5, 685, 'Purchase INV-20261016-0017', NULL, 1, '2026-10-16 13:42:00');
INSERT INTO public.loyalty_transactions VALUES (249, 2, 1001, 2, 'earned', 2, 687, 'Purchase INV-20261017-0010', NULL, 1, '2026-10-17 05:02:00');
INSERT INTO public.loyalty_transactions VALUES (250, 2, 1004, 2, 'earned', 1, 688, 'Purchase INV-20261017-0013', NULL, 1, '2026-10-17 10:16:00');
INSERT INTO public.loyalty_transactions VALUES (251, 2, 1010, 2, 'earned', 2, 690, 'Purchase INV-20261018-0011', NULL, 1, '2026-10-18 09:16:00');
INSERT INTO public.loyalty_transactions VALUES (252, 3, 1011, 2, 'earned', 11, 614, 'Purchase INV-20261018-0012', NULL, 1, '2026-10-18 10:30:00');
INSERT INTO public.loyalty_transactions VALUES (253, 3, 1012, 2, 'earned', 2, 616, 'Purchase INV-20261018-0013', NULL, 1, '2026-10-18 10:52:00');
INSERT INTO public.loyalty_transactions VALUES (254, 3, 1014, 2, 'earned', 8, 624, 'Purchase INV-20261018-0015', NULL, 1, '2026-10-18 13:13:00');
INSERT INTO public.loyalty_transactions VALUES (255, 3, 1015, 2, 'earned', 2, 626, 'Purchase INV-20261019-0009', NULL, 1, '2026-10-19 04:35:00');
INSERT INTO public.loyalty_transactions VALUES (256, 2, 1018, 2, 'earned', 10, 700, 'Purchase INV-20261019-0012', NULL, 1, '2026-10-19 05:05:00');
INSERT INTO public.loyalty_transactions VALUES (257, 2, 1022, 2, 'earned', 1, 701, 'Purchase INV-20261019-0016', NULL, 1, '2026-10-19 10:19:00');
INSERT INTO public.loyalty_transactions VALUES (258, 3, 1033, 2, 'earned', 12, 638, 'Purchase INV-20261021-0010', NULL, 1, '2026-10-21 05:32:00');
INSERT INTO public.loyalty_transactions VALUES (259, 3, 1036, 2, 'earned', 9, 647, 'Purchase INV-20261021-0013', NULL, 1, '2026-10-21 13:45:00');
INSERT INTO public.loyalty_transactions VALUES (260, 2, 1038, 2, 'earned', 3, 704, 'Purchase INV-20261022-0011', NULL, 1, '2026-10-22 04:18:00');
INSERT INTO public.loyalty_transactions VALUES (261, 2, 1039, 2, 'earned', 4, 708, 'Purchase INV-20261022-0012', NULL, 1, '2026-10-22 04:19:00');
INSERT INTO public.loyalty_transactions VALUES (262, 3, 1057, 2, 'earned', 2, 649, 'Purchase INV-20261024-0014', NULL, 1, '2026-10-24 11:30:00');
INSERT INTO public.loyalty_transactions VALUES (263, 3, 1059, 2, 'earned', 6, 655, 'Purchase INV-20261024-0016', NULL, 1, '2026-10-24 14:27:00');
INSERT INTO public.loyalty_transactions VALUES (264, 2, 1066, 2, 'earned', 13, 721, 'Purchase INV-20261026-0011', NULL, 1, '2026-10-26 10:23:00');
INSERT INTO public.loyalty_transactions VALUES (265, 3, 1068, 2, 'earned', 2, 657, 'Purchase INV-20261026-0013', NULL, 1, '2026-10-26 15:48:00');
INSERT INTO public.loyalty_transactions VALUES (266, 2, 1069, 2, 'earned', 5, 726, 'Purchase INV-20261027-0010', NULL, 1, '2026-10-27 05:03:00');
INSERT INTO public.loyalty_transactions VALUES (267, 3, 1073, 2, 'earned', 9, 666, 'Purchase INV-20261027-0014', NULL, 1, '2026-10-27 13:26:00');
INSERT INTO public.loyalty_transactions VALUES (268, 2, 1079, 2, 'earned', 6, 732, 'Purchase INV-20261028-0012', NULL, 1, '2026-10-28 09:16:00');
INSERT INTO public.loyalty_transactions VALUES (269, 2, 1083, 2, 'earned', 2, 734, 'Purchase INV-20261028-0016', NULL, 1, '2026-10-28 15:33:00');
INSERT INTO public.loyalty_transactions VALUES (270, 3, 1087, 2, 'earned', 2, 668, 'Purchase INV-20261029-0013', NULL, 1, '2026-10-29 08:49:00');
INSERT INTO public.loyalty_transactions VALUES (271, 2, 1089, 2, 'earned', 5, 739, 'Purchase INV-20261029-0015', NULL, 1, '2026-10-29 10:34:00');
INSERT INTO public.loyalty_transactions VALUES (272, 2, 1095, 2, 'earned', 5, 744, 'Purchase INV-20261030-0012', NULL, 1, '2026-10-30 13:25:00');
INSERT INTO public.loyalty_transactions VALUES (273, 2, 1105, 2, 'earned', 9, 753, 'Purchase INV-20261031-0013', NULL, 1, '2026-10-31 15:26:00');
INSERT INTO public.loyalty_transactions VALUES (274, 3, 1108, 2, 'earned', 3, 671, 'Purchase INV-20261101-0013', NULL, 1, '2026-11-01 05:44:00');
INSERT INTO public.loyalty_transactions VALUES (275, 3, 1110, 2, 'earned', 2, 673, 'Purchase INV-20261101-0015', NULL, 1, '2026-11-01 10:28:00');
INSERT INTO public.loyalty_transactions VALUES (276, 2, 1115, 2, 'earned', 7, 760, 'Purchase INV-20261102-0011', NULL, 1, '2026-11-02 06:26:00');
INSERT INTO public.loyalty_transactions VALUES (277, 2, 1121, 2, 'earned', 14, 774, 'Purchase INV-20261103-0012', NULL, 1, '2026-11-03 07:51:00');
INSERT INTO public.loyalty_transactions VALUES (278, 3, 1123, 2, 'earned', 3, 676, 'Purchase INV-20261103-0014', NULL, 1, '2026-11-03 10:57:00');
INSERT INTO public.loyalty_transactions VALUES (279, 2, 1125, 2, 'earned', 6, 780, 'Purchase INV-20261103-0016', NULL, 1, '2026-11-03 14:41:00');
INSERT INTO public.loyalty_transactions VALUES (280, 2, 1134, 2, 'earned', 1, 781, 'Purchase INV-20261105-0013', NULL, 1, '2026-11-05 07:24:00');
INSERT INTO public.loyalty_transactions VALUES (281, 3, 1146, 2, 'earned', 7, 683, 'Purchase INV-20261106-0015', NULL, 1, '2026-11-06 08:23:00');
INSERT INTO public.loyalty_transactions VALUES (282, 3, 1151, 2, 'earned', 10, 693, 'Purchase INV-20261107-0011', NULL, 1, '2026-11-07 10:55:00');
INSERT INTO public.loyalty_transactions VALUES (283, 3, 1156, 2, 'earned', 36, 729, 'Purchase INV-20261108-0010', NULL, 1, '2026-11-08 06:32:00');
INSERT INTO public.loyalty_transactions VALUES (284, 3, 1158, 2, 'earned', 6, 735, 'Purchase INV-20261108-0012', NULL, 1, '2026-11-08 13:01:00');
INSERT INTO public.loyalty_transactions VALUES (285, 3, 1163, 2, 'earned', 6, 741, 'Purchase INV-20261109-0011', NULL, 1, '2026-11-09 07:37:00');
INSERT INTO public.loyalty_transactions VALUES (286, 3, 1166, 2, 'earned', 2, 743, 'Purchase INV-20261109-0014', NULL, 1, '2026-11-09 12:08:00');
INSERT INTO public.loyalty_transactions VALUES (287, 3, 1182, 2, 'earned', 6, 749, 'Purchase INV-20261111-0015', NULL, 1, '2026-11-11 14:27:00');
INSERT INTO public.loyalty_transactions VALUES (288, 3, 1184, 2, 'earned', 6, 755, 'Purchase INV-20261112-0010', NULL, 1, '2026-11-12 10:30:00');
INSERT INTO public.loyalty_transactions VALUES (289, 2, 1186, 2, 'earned', 2, 783, 'Purchase INV-20261112-0012', NULL, 1, '2026-11-12 12:49:00');
INSERT INTO public.loyalty_transactions VALUES (290, 2, 1188, 2, 'earned', 9, 792, 'Purchase INV-20261112-0014', NULL, 1, '2026-11-12 15:51:00');
INSERT INTO public.loyalty_transactions VALUES (291, 2, 1193, 2, 'earned', 9, 801, 'Purchase INV-20261113-0012', NULL, 1, '2026-11-13 12:28:00');
INSERT INTO public.loyalty_transactions VALUES (292, 2, 1194, 2, 'earned', 1, 802, 'Purchase INV-20261113-0013', NULL, 1, '2026-11-13 13:54:00');
INSERT INTO public.loyalty_transactions VALUES (293, 2, 1203, 2, 'earned', 39, 841, 'Purchase INV-20261115-0010', NULL, 1, '2026-11-15 07:04:00');
INSERT INTO public.loyalty_transactions VALUES (294, 2, 1206, 2, 'earned', 2, 843, 'Purchase INV-20261115-0013', NULL, 1, '2026-11-15 12:30:00');
INSERT INTO public.loyalty_transactions VALUES (295, 2, 1210, 2, 'earned', 5, 848, 'Purchase INV-20261116-0011', NULL, 1, '2026-11-16 06:35:00');
INSERT INTO public.loyalty_transactions VALUES (296, 2, 1215, 2, 'earned', 4, 852, 'Purchase INV-20261116-0016', NULL, 1, '2026-11-16 13:56:00');
INSERT INTO public.loyalty_transactions VALUES (297, 2, 1217, 2, 'earned', 2, 854, 'Purchase INV-20261117-0011', NULL, 1, '2026-11-17 05:18:00');
INSERT INTO public.loyalty_transactions VALUES (298, 3, 1219, 2, 'earned', 6, 761, 'Purchase INV-20261117-0013', NULL, 1, '2026-11-17 07:03:00');
INSERT INTO public.loyalty_transactions VALUES (299, 2, 1222, 2, 'earned', 4, 858, 'Purchase INV-20261117-0016', NULL, 1, '2026-11-17 13:32:00');
INSERT INTO public.loyalty_transactions VALUES (300, 3, 1225, 2, 'earned', 4, 765, 'Purchase INV-20261118-0011', NULL, 1, '2026-11-18 04:54:00');
INSERT INTO public.loyalty_transactions VALUES (301, 3, 1227, 2, 'earned', 1, 766, 'Purchase INV-20261118-0013', NULL, 1, '2026-11-18 06:34:00');
INSERT INTO public.loyalty_transactions VALUES (302, 2, 1229, 2, 'earned', 4, 862, 'Purchase INV-20261118-0015', NULL, 1, '2026-11-18 07:44:00');
INSERT INTO public.loyalty_transactions VALUES (303, 3, 1230, 2, 'earned', 2, 768, 'Purchase INV-20261118-0016', NULL, 1, '2026-11-18 07:59:00');
INSERT INTO public.loyalty_transactions VALUES (304, 3, 1234, 2, 'earned', 7, 775, 'Purchase INV-20261118-0020', NULL, 1, '2026-11-18 09:50:00');
INSERT INTO public.loyalty_transactions VALUES (305, 2, 1239, 2, 'earned', 4, 866, 'Purchase INV-20261119-0012', NULL, 1, '2026-11-19 11:25:00');
INSERT INTO public.loyalty_transactions VALUES (306, 2, 1241, 2, 'earned', 2, 868, 'Purchase INV-20261119-0014', NULL, 1, '2026-11-19 12:24:00');
INSERT INTO public.loyalty_transactions VALUES (307, 2, 1242, 2, 'earned', 6, 874, 'Purchase INV-20261119-0015', NULL, 1, '2026-11-19 14:07:00');
INSERT INTO public.loyalty_transactions VALUES (308, 3, 1243, 2, 'earned', 4, 779, 'Purchase INV-20261119-0016', NULL, 1, '2026-11-19 15:19:00');
INSERT INTO public.loyalty_transactions VALUES (309, 3, 1247, 2, 'earned', 2, 781, 'Purchase INV-20261120-0013', NULL, 1, '2026-11-20 06:51:00');
INSERT INTO public.loyalty_transactions VALUES (310, 2, 1252, 2, 'earned', 12, 886, 'Purchase INV-20261121-0010', NULL, 1, '2026-11-21 06:57:00');
INSERT INTO public.loyalty_transactions VALUES (311, 2, 1255, 2, 'earned', 1, 887, 'Purchase INV-20261121-0013', NULL, 1, '2026-11-21 15:04:00');
INSERT INTO public.loyalty_transactions VALUES (312, 2, 1259, 2, 'earned', 4, 891, 'Purchase INV-20261122-0013', NULL, 1, '2026-11-22 11:28:00');
INSERT INTO public.loyalty_transactions VALUES (313, 2, 1261, 2, 'earned', 6, 897, 'Purchase INV-20261122-0015', NULL, 1, '2026-11-22 15:17:00');
INSERT INTO public.loyalty_transactions VALUES (314, 3, 1262, 2, 'earned', 1, 782, 'Purchase INV-20261123-0010', NULL, 1, '2026-11-23 04:34:00');
INSERT INTO public.loyalty_transactions VALUES (315, 3, 1263, 2, 'earned', 11, 793, 'Purchase INV-20261123-0011', NULL, 1, '2026-11-23 05:08:00');
INSERT INTO public.loyalty_transactions VALUES (316, 2, 1264, 2, 'earned', 4, 901, 'Purchase INV-20261123-0012', NULL, 1, '2026-11-23 06:16:00');
INSERT INTO public.loyalty_transactions VALUES (317, 3, 1266, 2, 'earned', 9, 802, 'Purchase INV-20261123-0014', NULL, 1, '2026-11-23 10:49:00');
INSERT INTO public.loyalty_transactions VALUES (318, 3, 1269, 2, 'earned', 6, 808, 'Purchase INV-20261123-0017', NULL, 1, '2026-11-23 15:35:00');
INSERT INTO public.loyalty_transactions VALUES (319, 3, 1271, 2, 'earned', 4, 812, 'Purchase INV-20261124-0012', NULL, 1, '2026-11-24 07:43:00');
INSERT INTO public.loyalty_transactions VALUES (320, 2, 1276, 2, 'earned', 2, 903, 'Purchase INV-20261124-0017', NULL, 1, '2026-11-24 11:14:00');
INSERT INTO public.loyalty_transactions VALUES (321, 2, 1278, 2, 'earned', 11, 914, 'Purchase INV-20261125-0007', NULL, 1, '2026-11-25 04:13:00');
INSERT INTO public.loyalty_transactions VALUES (322, 3, 1281, 2, 'earned', 2, 814, 'Purchase INV-20261125-0010', NULL, 1, '2026-11-25 11:11:00');
INSERT INTO public.loyalty_transactions VALUES (323, 3, 1286, 2, 'earned', 5, 819, 'Purchase INV-20261126-0010', NULL, 1, '2026-11-26 04:09:00');
INSERT INTO public.loyalty_transactions VALUES (324, 2, 1287, 2, 'earned', 5, 919, 'Purchase INV-20261126-0011', NULL, 1, '2026-11-26 05:09:00');
INSERT INTO public.loyalty_transactions VALUES (325, 2, 1291, 2, 'earned', 6, 925, 'Purchase INV-20261126-0015', NULL, 1, '2026-11-26 11:47:00');
INSERT INTO public.loyalty_transactions VALUES (326, 3, 1297, 2, 'earned', 4, 823, 'Purchase INV-20261127-0015', NULL, 1, '2026-11-27 11:59:00');
INSERT INTO public.loyalty_transactions VALUES (327, 2, 1300, 2, 'earned', 2, 927, 'Purchase INV-20261127-0018', NULL, 1, '2026-11-27 15:26:00');
INSERT INTO public.loyalty_transactions VALUES (328, 3, 1302, 2, 'earned', 2, 825, 'Purchase INV-20261128-0009', NULL, 1, '2026-11-28 05:21:00');
INSERT INTO public.loyalty_transactions VALUES (329, 3, 1305, 2, 'earned', 2, 827, 'Purchase INV-20261128-0012', NULL, 1, '2026-11-28 08:18:00');
INSERT INTO public.loyalty_transactions VALUES (330, 3, 1308, 2, 'earned', 9, 836, 'Purchase INV-20261128-0015', NULL, 1, '2026-11-28 14:38:00');
INSERT INTO public.loyalty_transactions VALUES (331, 3, 1309, 2, 'earned', 3, 839, 'Purchase INV-20261128-0016', NULL, 1, '2026-11-28 15:26:00');
INSERT INTO public.loyalty_transactions VALUES (332, 2, 1315, 2, 'earned', 4, 931, 'Purchase INV-20261129-0016', NULL, 1, '2026-11-29 14:56:00');
INSERT INTO public.loyalty_transactions VALUES (333, 2, 1316, 2, 'earned', 34, 965, 'Purchase INV-20261129-0017', NULL, 1, '2026-11-29 15:03:00');
INSERT INTO public.loyalty_transactions VALUES (334, 2, 1335, 2, 'earned', 5, 970, 'Purchase INV-20261202-0011', NULL, 1, '2026-12-02 04:16:00');
INSERT INTO public.loyalty_transactions VALUES (335, 2, 1340, 2, 'earned', 8, 978, 'Purchase INV-20261202-0016', NULL, 1, '2026-12-02 10:22:00');
INSERT INTO public.loyalty_transactions VALUES (336, 3, 1342, 2, 'earned', 8, 847, 'Purchase INV-20261203-0008', NULL, 1, '2026-12-03 05:37:00');
INSERT INTO public.loyalty_transactions VALUES (337, 2, 1346, 2, 'earned', 4, 982, 'Purchase INV-20261203-0012', NULL, 1, '2026-12-03 11:36:00');
INSERT INTO public.loyalty_transactions VALUES (338, 3, 1348, 2, 'earned', 6, 853, 'Purchase INV-20261203-0014', NULL, 1, '2026-12-03 13:44:00');
INSERT INTO public.loyalty_transactions VALUES (339, 3, 1349, 2, 'earned', 2, 855, 'Purchase INV-20261203-0015', NULL, 1, '2026-12-03 13:59:00');
INSERT INTO public.loyalty_transactions VALUES (340, 2, 1355, 2, 'earned', 1, 983, 'Purchase INV-20261204-0017', NULL, 1, '2026-12-04 10:43:00');
INSERT INTO public.loyalty_transactions VALUES (341, 2, 1356, 2, 'earned', 2, 985, 'Purchase INV-20261204-0018', NULL, 1, '2026-12-04 10:55:00');
INSERT INTO public.loyalty_transactions VALUES (342, 2, 1362, 2, 'earned', 3, 988, 'Purchase INV-20261205-0012', NULL, 1, '2026-12-05 09:27:00');
INSERT INTO public.loyalty_transactions VALUES (343, 2, 1368, 2, 'earned', 6, 994, 'Purchase INV-20261206-0013', NULL, 1, '2026-12-06 07:36:00');
INSERT INTO public.loyalty_transactions VALUES (344, 2, 1370, 2, 'earned', 9, 1003, 'Purchase INV-20261206-0015', NULL, 1, '2026-12-06 10:46:00');
INSERT INTO public.loyalty_transactions VALUES (345, 3, 1371, 2, 'earned', 34, 889, 'Purchase INV-20261206-0016', NULL, 1, '2026-12-06 13:56:00');
INSERT INTO public.loyalty_transactions VALUES (346, 2, 1372, 2, 'earned', 5, 1008, 'Purchase INV-20261206-0017', NULL, 1, '2026-12-06 16:00:00');
INSERT INTO public.loyalty_transactions VALUES (347, 3, 1376, 2, 'earned', 6, 895, 'Purchase INV-20261207-0012', NULL, 1, '2026-12-07 14:33:00');
INSERT INTO public.loyalty_transactions VALUES (348, 2, 1381, 2, 'earned', 8, 1016, 'Purchase INV-20261208-0014', NULL, 1, '2026-12-08 10:42:00');
INSERT INTO public.loyalty_transactions VALUES (349, 3, 1382, 2, 'earned', 4, 899, 'Purchase INV-20261208-0015', NULL, 1, '2026-12-08 12:22:00');
INSERT INTO public.loyalty_transactions VALUES (350, 2, 1393, 2, 'earned', 3, 1019, 'Purchase INV-20261210-0010', NULL, 1, '2026-12-10 05:43:00');
INSERT INTO public.loyalty_transactions VALUES (351, 2, 1395, 2, 'earned', 2, 1021, 'Purchase INV-20261210-0012', NULL, 1, '2026-12-10 07:44:00');
INSERT INTO public.loyalty_transactions VALUES (352, 3, 1400, 2, 'earned', 4, 903, 'Purchase INV-20261211-0011', NULL, 1, '2026-12-11 05:34:00');
INSERT INTO public.loyalty_transactions VALUES (353, 3, 1402, 2, 'earned', 2, 905, 'Purchase INV-20261211-0013', NULL, 1, '2026-12-11 07:57:00');
INSERT INTO public.loyalty_transactions VALUES (354, 3, 1406, 2, 'earned', 4, 909, 'Purchase INV-20261212-0013', NULL, 1, '2026-12-12 07:08:00');
INSERT INTO public.loyalty_transactions VALUES (355, 2, 1408, 2, 'earned', 7, 1028, 'Purchase INV-20261212-0015', NULL, 1, '2026-12-12 09:10:00');
INSERT INTO public.loyalty_transactions VALUES (356, 3, 1413, 2, 'earned', 3, 912, 'Purchase INV-20261213-0011', NULL, 1, '2026-12-13 09:58:00');
INSERT INTO public.loyalty_transactions VALUES (357, 3, 1417, 2, 'earned', 2, 914, 'Purchase INV-20261213-0015', NULL, 1, '2026-12-13 14:41:00');
INSERT INTO public.loyalty_transactions VALUES (358, 3, 1422, 2, 'earned', 10, 924, 'Purchase INV-20261214-0013', NULL, 1, '2026-12-14 11:12:00');
INSERT INTO public.loyalty_transactions VALUES (359, 2, 1429, 2, 'earned', 4, 1032, 'Purchase INV-20261215-0012', NULL, 1, '2026-12-15 10:10:00');
INSERT INTO public.loyalty_transactions VALUES (360, 3, 1435, 2, 'earned', 4, 928, 'Purchase INV-20261216-0014', NULL, 1, '2026-12-16 11:32:00');


--
-- Data for Name: medicines; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.medicines VALUES (1, 'Panadol', 'Paracetamol', 1, 'GSK', '8999990000001', 'Demo record: Panadol (Paracetamol).', 'Tablet', '500 mg', '10x10', 6.50, 9.00, 100, false, false, true, '2026-12-17 14:28:49.074088');
INSERT INTO public.medicines VALUES (2, 'Brufen', 'Ibuprofen', 1, 'Abbott', '8999990000002', 'Demo record: Brufen (Ibuprofen).', 'Tablet', '400 mg', '10x10', 9.00, 13.00, 60, false, false, true, '2026-12-17 14:28:49.074091');
INSERT INTO public.medicines VALUES (3, 'Calpol Syrup', 'Paracetamol', 1, 'GSK', '8999990000003', 'Demo record: Calpol Syrup (Paracetamol).', 'Syrup', '120 mg/5 ml', '90 ml', 95.00, 130.00, 20, false, false, true, '2026-12-17 14:28:49.074091');
INSERT INTO public.medicines VALUES (4, 'Augmentin', 'Amoxicillin + Clavulanic acid', 2, 'GSK', '8999990000004', 'Demo record: Augmentin (Amoxicillin + Clavulanic acid).', 'Tablet', '625 mg', '6 tablets', 330.00, 420.00, 20, true, false, true, '2026-12-17 14:28:49.074092');
INSERT INTO public.medicines VALUES (5, 'Amoxil', 'Amoxicillin', 2, 'GSK', '8999990000005', 'Demo record: Amoxil (Amoxicillin).', 'Capsule', '500 mg', '12 capsules', 120.00, 165.00, 25, true, false, true, '2026-12-17 14:28:49.074092');
INSERT INTO public.medicines VALUES (6, 'Flagyl', 'Metronidazole', 2, 'Sanofi', '8999990000006', 'Demo record: Flagyl (Metronidazole).', 'Tablet', '400 mg', '20 tablets', 70.00, 95.00, 25, true, false, true, '2026-12-17 14:28:49.074093');
INSERT INTO public.medicines VALUES (7, 'Risek', 'Omeprazole', 3, 'Getz Pharma', '8999990000007', 'Demo record: Risek (Omeprazole).', 'Capsule', '20 mg', '14 capsules', 150.00, 195.00, 30, false, false, true, '2026-12-17 14:28:49.074093');
INSERT INTO public.medicines VALUES (8, 'Gaviscon Liquid', 'Sodium alginate', 3, 'Reckitt', '8999990000008', 'Demo record: Gaviscon Liquid (Sodium alginate).', 'Suspension', '150 ml', '150 ml', 350.00, 450.00, 12, false, false, true, '2026-12-17 14:28:49.074093');
INSERT INTO public.medicines VALUES (9, 'ORS Sachet', 'Oral rehydration salts', 3, 'Local Mfr', '8999990000009', 'Demo record: ORS Sachet (Oral rehydration salts).', 'Powder', 'Standard', '1 sachet', 18.00, 28.00, 80, false, false, true, '2026-12-17 14:28:49.074094');
INSERT INTO public.medicines VALUES (10, 'Zyrtec', 'Cetirizine', 4, 'GSK', '8999990000010', 'Demo record: Zyrtec (Cetirizine).', 'Tablet', '10 mg', '10 tablets', 85.00, 120.00, 30, false, false, true, '2026-12-17 14:28:49.074094');
INSERT INTO public.medicines VALUES (11, 'Arinac', 'Pseudoephedrine + Ibuprofen', 4, 'Abbott', '8999990000011', 'Demo record: Arinac (Pseudoephedrine + Ibuprofen).', 'Tablet', 'Combination', '10x10', 11.00, 16.00, 50, false, false, true, '2026-12-17 14:28:49.074094');
INSERT INTO public.medicines VALUES (12, 'Glucophage', 'Metformin', 5, 'Merck', '8999990000012', 'Demo record: Glucophage (Metformin).', 'Tablet', '500 mg', '50 tablets', 160.00, 215.00, 25, true, false, true, '2026-12-17 14:28:49.074095');
INSERT INTO public.medicines VALUES (13, 'Lantus Insulin Pen', 'Insulin glargine', 5, 'Sanofi', '8999990000013', 'Demo record: Lantus Insulin Pen (Insulin glargine).', 'Injection', '100 IU/ml', '3 ml pen', 2900.00, 3400.00, 5, true, true, true, '2026-12-17 14:28:49.074095');
INSERT INTO public.medicines VALUES (14, 'Norvasc', 'Amlodipine', 6, 'Pfizer', '8999990000014', 'Demo record: Norvasc (Amlodipine).', 'Tablet', '5 mg', '10x3', 180.00, 240.00, 25, true, false, true, '2026-12-17 14:28:49.074095');
INSERT INTO public.medicines VALUES (15, 'Lipitor', 'Atorvastatin', 6, 'Pfizer', '8999990000015', 'Demo record: Lipitor (Atorvastatin).', 'Tablet', '20 mg', '10x3', 420.00, 540.00, 20, true, false, true, '2026-12-17 14:28:49.074096');
INSERT INTO public.medicines VALUES (16, 'Ventolin Inhaler', 'Salbutamol', 7, 'GSK', '8999990000016', 'Demo record: Ventolin Inhaler (Salbutamol).', 'Inhaler', '100 mcg', '200 doses', 520.00, 650.00, 10, false, false, true, '2026-12-17 14:28:49.074096');
INSERT INTO public.medicines VALUES (17, 'Surbex Z', 'Multivitamin + Zinc', 8, 'Abbott', '8999990000017', 'Demo record: Surbex Z (Multivitamin + Zinc).', 'Tablet', 'Multi', '30 tablets', 280.00, 360.00, 20, false, false, true, '2026-12-17 14:28:49.074096');
INSERT INTO public.medicines VALUES (18, 'Calcium-D Tablets', 'Calcium + Vitamin D3', 8, 'Local Mfr', '8999990000018', 'Demo record: Calcium-D Tablets (Calcium + Vitamin D3).', 'Tablet', '600 mg', '30 tablets', 190.00, 260.00, 15, false, false, true, '2026-12-17 14:28:49.074097');
INSERT INTO public.medicines VALUES (19, 'Betadine Solution', 'Povidone-iodine', 9, 'Mundipharma', '8999990000019', 'Demo record: Betadine Solution (Povidone-iodine).', 'Solution', '10%', '60 ml', 160.00, 215.00, 15, false, false, true, '2026-12-17 14:28:49.074097');
INSERT INTO public.medicines VALUES (20, 'Dettol Antiseptic', 'Chloroxylenol', 9, 'Reckitt', '8999990000020', 'Demo record: Dettol Antiseptic (Chloroxylenol).', 'Liquid', 'Standard', '250 ml', 280.00, 360.00, 12, false, false, true, '2026-12-17 14:28:49.074097');


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.permissions VALUES (1, 'dashboard.view', 'View dashboard');
INSERT INTO public.permissions VALUES (2, 'medicine.view', 'View medicines');
INSERT INTO public.permissions VALUES (3, 'medicine.manage', 'Add/edit/delete medicines');
INSERT INTO public.permissions VALUES (4, 'inventory.view', 'View inventory');
INSERT INTO public.permissions VALUES (5, 'inventory.manage', 'Adjust stock, record damage/missing');
INSERT INTO public.permissions VALUES (6, 'batch.manage', 'Manage batches');
INSERT INTO public.permissions VALUES (7, 'sales.create', 'Create sales / POS');
INSERT INTO public.permissions VALUES (8, 'sales.view', 'View sales history');
INSERT INTO public.permissions VALUES (9, 'sales.refund', 'Process returns and refunds');
INSERT INTO public.permissions VALUES (10, 'purchase.manage', 'Manage purchases');
INSERT INTO public.permissions VALUES (11, 'supplier.manage', 'Manage suppliers');
INSERT INTO public.permissions VALUES (12, 'expiry.view', 'View expiry management');
INSERT INTO public.permissions VALUES (13, 'insights.view', 'View smart insights');
INSERT INTO public.permissions VALUES (14, 'reports.view', 'View reports');
INSERT INTO public.permissions VALUES (15, 'reports.financial', 'View financial reports');
INSERT INTO public.permissions VALUES (16, 'customer.manage', 'Manage customers');
INSERT INTO public.permissions VALUES (17, 'expense.manage', 'Manage expenses');
INSERT INTO public.permissions VALUES (18, 'user.manage', 'Manage users and roles');
INSERT INTO public.permissions VALUES (19, 'settings.manage', 'Manage settings');
INSERT INTO public.permissions VALUES (20, 'activity.view', 'View activity logs');
INSERT INTO public.permissions VALUES (21, 'sales.view_all', 'View every cashier''s sales (not just own)');
INSERT INTO public.permissions VALUES (22, 'shift.manage', 'Open and close cashier shifts');
INSERT INTO public.permissions VALUES (23, 'temperature.manage', 'Record storage temperatures');
INSERT INTO public.permissions VALUES (24, 'system.backup', 'Download database backups');
INSERT INTO public.permissions VALUES (25, 'loyalty.view', 'View loyalty points history');
INSERT INTO public.permissions VALUES (26, 'loyalty.adjust', 'Manually adjust loyalty points (with a reason)');
INSERT INTO public.permissions VALUES (27, 'loyalty.all_branches', 'See loyalty activity of every branch');
INSERT INTO public.permissions VALUES (28, 'branch.switch', 'Switch between branches (each branch has its own stock, bills and sales)');


--
-- Data for Name: purchase_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.purchase_items VALUES (1, 1, 1, 1, 892, 6.50, 5798.00);
INSERT INTO public.purchase_items VALUES (2, 1, 1, 2, 120, 6.50, 780.00);
INSERT INTO public.purchase_items VALUES (3, 1, 2, 3, 405, 9.00, 3645.00);
INSERT INTO public.purchase_items VALUES (4, 2, 3, 4, 145, 95.00, 13775.00);
INSERT INTO public.purchase_items VALUES (5, 2, 4, 5, 184, 330.00, 60720.00);
INSERT INTO public.purchase_items VALUES (6, 2, 4, 6, 25, 330.00, 8250.00);
INSERT INTO public.purchase_items VALUES (7, 2, 5, 7, 169, 120.00, 20280.00);
INSERT INTO public.purchase_items VALUES (8, 3, 6, 8, 149, 70.00, 10430.00);
INSERT INTO public.purchase_items VALUES (9, 3, 7, 9, 258, 150.00, 38700.00);
INSERT INTO public.purchase_items VALUES (10, 3, 8, 10, 18, 350.00, 6300.00);
INSERT INTO public.purchase_items VALUES (11, 1, 9, 11, 539, 18.00, 9702.00);
INSERT INTO public.purchase_items VALUES (12, 2, 10, 12, 214, 85.00, 18190.00);
INSERT INTO public.purchase_items VALUES (13, 1, 11, 13, 445, 11.00, 4895.00);
INSERT INTO public.purchase_items VALUES (14, 3, 12, 14, 205, 160.00, 32800.00);
INSERT INTO public.purchase_items VALUES (15, 2, 13, 15, 22, 2900.00, 63800.00);
INSERT INTO public.purchase_items VALUES (16, 2, 14, 16, 167, 180.00, 30060.00);
INSERT INTO public.purchase_items VALUES (17, 2, 15, 17, 88, 420.00, 36960.00);
INSERT INTO public.purchase_items VALUES (18, 1, 16, 18, 60, 520.00, 31200.00);
INSERT INTO public.purchase_items VALUES (19, 3, 17, 19, 139, 280.00, 38920.00);
INSERT INTO public.purchase_items VALUES (20, 3, 18, 20, 14, 190.00, 2660.00);
INSERT INTO public.purchase_items VALUES (21, 3, 18, 21, 82, 190.00, 15580.00);
INSERT INTO public.purchase_items VALUES (22, 1, 19, 22, 66, 160.00, 10560.00);
INSERT INTO public.purchase_items VALUES (23, 1, 20, 23, 40, 280.00, 11200.00);
INSERT INTO public.purchase_items VALUES (24, 5, 1, 24, 431, 6.50, 2801.50);
INSERT INTO public.purchase_items VALUES (25, 5, 1, 25, 60, 6.50, 390.00);
INSERT INTO public.purchase_items VALUES (26, 6, 2, 26, 290, 9.00, 2610.00);
INSERT INTO public.purchase_items VALUES (27, 4, 4, 27, 80, 330.00, 26400.00);
INSERT INTO public.purchase_items VALUES (28, 4, 4, 28, 12, 330.00, 3960.00);
INSERT INTO public.purchase_items VALUES (29, 6, 6, 29, 152, 70.00, 10640.00);
INSERT INTO public.purchase_items VALUES (30, 5, 7, 30, 295, 150.00, 44250.00);
INSERT INTO public.purchase_items VALUES (31, 4, 8, 31, 110, 350.00, 38500.00);
INSERT INTO public.purchase_items VALUES (32, 5, 9, 32, 544, 18.00, 9792.00);
INSERT INTO public.purchase_items VALUES (33, 4, 10, 33, 300, 85.00, 25500.00);
INSERT INTO public.purchase_items VALUES (34, 6, 11, 34, 40, 11.00, 440.00);
INSERT INTO public.purchase_items VALUES (35, 4, 12, 35, 138, 160.00, 22080.00);
INSERT INTO public.purchase_items VALUES (36, 5, 13, 36, 16, 2900.00, 46400.00);
INSERT INTO public.purchase_items VALUES (37, 5, 14, 37, 130, 180.00, 23400.00);
INSERT INTO public.purchase_items VALUES (38, 6, 15, 38, 82, 420.00, 34440.00);
INSERT INTO public.purchase_items VALUES (39, 4, 16, 39, 57, 520.00, 29640.00);
INSERT INTO public.purchase_items VALUES (40, 6, 18, 40, 96, 190.00, 18240.00);
INSERT INTO public.purchase_items VALUES (41, 5, 19, 41, 50, 160.00, 8000.00);
INSERT INTO public.purchase_items VALUES (42, 4, 20, 42, 84, 280.00, 23520.00);


--
-- Data for Name: purchases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.purchases VALUES (1, 'PO-DEMO-001', 1, 1, 1, '2026-09-17', 77780.00, 77780.00, 'paid', 'Demo purchase generated by seed data');
INSERT INTO public.purchases VALUES (2, 'PO-DEMO-002', 2, 1, 1, '2026-09-17', 252035.00, 126017.50, 'partial', 'Demo purchase generated by seed data');
INSERT INTO public.purchases VALUES (3, 'PO-DEMO-003', 3, 1, 1, '2026-09-17', 145390.00, 0.00, 'unpaid', 'Demo purchase generated by seed data');
INSERT INTO public.purchases VALUES (4, 'PO-DEMO-B2-001', 1, 2, 1, '2026-09-17', 169600.00, 0.00, 'unpaid', 'Demo purchase generated by seed data');
INSERT INTO public.purchases VALUES (5, 'PO-DEMO-B2-002', 2, 2, 1, '2026-09-17', 135033.50, 135033.50, 'paid', 'Demo purchase generated by seed data');
INSERT INTO public.purchases VALUES (6, 'PO-DEMO-B2-003', 3, 2, 1, '2026-09-17', 66370.00, 33185.00, 'partial', 'Demo purchase generated by seed data');


--
-- Data for Name: returns; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.role_permissions VALUES (1, 4);
INSERT INTO public.role_permissions VALUES (1, 22);
INSERT INTO public.role_permissions VALUES (1, 10);
INSERT INTO public.role_permissions VALUES (1, 23);
INSERT INTO public.role_permissions VALUES (1, 5);
INSERT INTO public.role_permissions VALUES (1, 24);
INSERT INTO public.role_permissions VALUES (1, 6);
INSERT INTO public.role_permissions VALUES (1, 25);
INSERT INTO public.role_permissions VALUES (1, 8);
INSERT INTO public.role_permissions VALUES (1, 26);
INSERT INTO public.role_permissions VALUES (1, 7);
INSERT INTO public.role_permissions VALUES (1, 27);
INSERT INTO public.role_permissions VALUES (1, 9);
INSERT INTO public.role_permissions VALUES (1, 28);
INSERT INTO public.role_permissions VALUES (1, 11);
INSERT INTO public.role_permissions VALUES (1, 12);
INSERT INTO public.role_permissions VALUES (1, 13);
INSERT INTO public.role_permissions VALUES (1, 14);
INSERT INTO public.role_permissions VALUES (1, 15);
INSERT INTO public.role_permissions VALUES (1, 16);
INSERT INTO public.role_permissions VALUES (1, 1);
INSERT INTO public.role_permissions VALUES (1, 17);
INSERT INTO public.role_permissions VALUES (1, 2);
INSERT INTO public.role_permissions VALUES (1, 18);
INSERT INTO public.role_permissions VALUES (1, 21);
INSERT INTO public.role_permissions VALUES (1, 3);
INSERT INTO public.role_permissions VALUES (1, 19);
INSERT INTO public.role_permissions VALUES (1, 20);
INSERT INTO public.role_permissions VALUES (2, 12);
INSERT INTO public.role_permissions VALUES (2, 25);
INSERT INTO public.role_permissions VALUES (2, 8);
INSERT INTO public.role_permissions VALUES (2, 2);
INSERT INTO public.role_permissions VALUES (2, 13);
INSERT INTO public.role_permissions VALUES (2, 7);
INSERT INTO public.role_permissions VALUES (2, 4);
INSERT INTO public.role_permissions VALUES (2, 21);
INSERT INTO public.role_permissions VALUES (2, 14);
INSERT INTO public.role_permissions VALUES (2, 9);
INSERT INTO public.role_permissions VALUES (2, 1);
INSERT INTO public.role_permissions VALUES (2, 3);
INSERT INTO public.role_permissions VALUES (2, 23);
INSERT INTO public.role_permissions VALUES (2, 5);
INSERT INTO public.role_permissions VALUES (2, 16);
INSERT INTO public.role_permissions VALUES (2, 6);
INSERT INTO public.role_permissions VALUES (3, 8);
INSERT INTO public.role_permissions VALUES (3, 2);
INSERT INTO public.role_permissions VALUES (3, 7);
INSERT INTO public.role_permissions VALUES (3, 9);
INSERT INTO public.role_permissions VALUES (3, 22);
INSERT INTO public.role_permissions VALUES (3, 16);


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.roles VALUES (1, 'Admin', 'Pharmacy owner with full access');
INSERT INTO public.roles VALUES (2, 'Pharmacist', 'Manages medicines, batches, inventory and sales');
INSERT INTO public.roles VALUES (3, 'Cashier', 'Handles billing and receipts');


--
-- Data for Name: sale_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.sale_items VALUES (1, 1, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2, 1, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (3, 2, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (4, 2, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (5, 3, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (6, 3, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (7, 4, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (8, 4, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (9, 4, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (10, 5, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (11, 5, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (12, 6, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (13, 7, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (14, 7, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (15, 8, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (16, 9, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (17, 9, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (18, 9, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (19, 10, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (20, 10, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (21, 11, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (22, 12, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (23, 12, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (24, 13, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (25, 14, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (26, 14, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (27, 14, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (28, 15, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (29, 16, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (30, 16, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (31, 17, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (32, 18, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (33, 19, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (34, 20, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (35, 21, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (36, 21, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (37, 22, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (38, 23, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (39, 23, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (40, 23, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (41, 24, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (42, 24, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (43, 24, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (44, 25, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (45, 25, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (46, 25, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (47, 26, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (48, 27, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (49, 27, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (50, 28, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (51, 29, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (52, 30, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (53, 30, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (54, 31, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (55, 32, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (56, 33, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (57, 33, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (58, 34, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (59, 35, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (60, 36, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (61, 36, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (62, 37, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (63, 38, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (64, 38, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (65, 39, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (66, 40, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (67, 41, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (68, 41, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (69, 42, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (70, 42, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (71, 42, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (72, 43, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (73, 44, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (74, 44, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (75, 45, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (76, 45, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (77, 45, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (78, 46, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (79, 46, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (80, 47, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (81, 47, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (82, 47, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (83, 48, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (84, 48, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (85, 48, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (86, 49, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (87, 50, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (88, 51, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (89, 51, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (90, 51, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (91, 52, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (92, 52, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (93, 52, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (94, 53, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (95, 53, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (96, 53, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (97, 54, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (98, 54, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (99, 54, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (100, 55, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (101, 55, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (102, 55, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (103, 56, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (104, 56, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (105, 56, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (106, 57, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (107, 57, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (108, 58, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (109, 58, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (110, 58, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (111, 59, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (112, 60, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (113, 60, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (114, 61, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (115, 62, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (116, 62, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (117, 62, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (118, 63, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (119, 64, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (120, 65, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (121, 65, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (122, 65, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (123, 66, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (124, 67, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (125, 68, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (126, 69, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (127, 70, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (128, 71, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (129, 71, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (130, 71, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (131, 72, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (132, 72, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (133, 73, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (134, 74, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (135, 75, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (136, 76, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (137, 76, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (138, 76, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (139, 77, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (140, 78, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (141, 79, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (142, 80, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (143, 81, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (144, 81, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (145, 81, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (146, 82, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (147, 82, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (148, 82, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (149, 83, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (150, 84, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (151, 85, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (152, 86, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (153, 86, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (154, 86, 10, 12, 1, 120.00, 120.00);
INSERT INTO public.sale_items VALUES (155, 87, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (156, 87, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (157, 88, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (158, 89, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (159, 89, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (160, 89, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (161, 90, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (162, 90, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (163, 91, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (164, 91, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (165, 91, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (166, 92, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (167, 92, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (168, 92, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (169, 93, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (170, 94, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (171, 94, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (172, 94, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (173, 95, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (174, 95, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (175, 95, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (176, 96, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (177, 96, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (178, 97, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (179, 98, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (180, 98, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (181, 98, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (182, 99, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (183, 100, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (184, 100, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (185, 100, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (186, 101, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (187, 101, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (188, 102, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (189, 103, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (190, 103, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (191, 103, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (192, 104, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (193, 104, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (194, 105, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (195, 106, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (196, 107, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (197, 107, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (198, 107, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (199, 108, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (200, 109, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (201, 109, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (202, 110, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (203, 110, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (204, 110, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (205, 111, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (206, 111, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (207, 112, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (208, 112, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (209, 113, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (210, 113, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (211, 114, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (212, 115, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (213, 115, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (214, 116, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (215, 116, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (216, 116, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (217, 117, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (218, 118, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (219, 118, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (220, 119, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (221, 119, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (222, 119, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (223, 120, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (224, 121, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (225, 122, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (226, 123, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (227, 124, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (228, 125, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (229, 125, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (230, 126, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (231, 127, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (232, 127, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (233, 127, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (234, 128, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (235, 129, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (236, 129, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (237, 130, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (238, 131, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (239, 132, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (240, 133, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (241, 133, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (242, 134, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (243, 134, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (244, 135, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (245, 136, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (246, 137, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (247, 137, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (248, 138, 20, 23, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (249, 139, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (250, 140, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (251, 140, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (252, 140, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (253, 141, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (254, 142, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (255, 142, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (256, 142, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (257, 143, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (258, 143, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (259, 144, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (260, 144, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (261, 145, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (262, 145, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (263, 145, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (264, 146, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (265, 147, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (266, 148, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (267, 148, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (268, 149, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (269, 150, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (270, 151, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (271, 152, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (272, 153, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (273, 153, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (274, 154, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (275, 154, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (276, 154, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (277, 155, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (278, 155, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (279, 156, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (280, 156, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (281, 156, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (282, 157, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (283, 158, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (284, 159, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (285, 159, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (286, 160, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (287, 161, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (288, 161, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (289, 162, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (290, 162, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (291, 162, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (292, 163, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (293, 164, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (294, 164, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (295, 165, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (296, 166, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (297, 167, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (298, 167, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (299, 167, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (300, 168, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (301, 168, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (302, 169, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (303, 170, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (304, 170, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (305, 171, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (306, 171, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (307, 171, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (308, 172, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (309, 172, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (310, 173, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (311, 173, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (312, 173, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (313, 174, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (314, 174, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (315, 174, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (316, 175, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (317, 175, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (318, 176, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (319, 177, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (320, 178, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (321, 179, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (322, 180, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (323, 180, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (324, 181, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (325, 181, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (326, 182, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (327, 183, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (328, 184, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (329, 185, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (330, 186, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (331, 186, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (332, 186, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (333, 187, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (334, 187, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (335, 188, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (336, 189, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (337, 189, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (338, 190, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (339, 190, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (340, 191, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (341, 192, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (342, 193, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (343, 194, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (344, 194, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (345, 195, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (346, 196, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (347, 196, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (348, 196, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (349, 197, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (350, 197, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (351, 197, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (352, 198, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (353, 198, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (354, 198, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (355, 199, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (356, 199, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (357, 199, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (358, 200, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (359, 201, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (360, 201, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (361, 201, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (362, 202, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (363, 202, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (364, 203, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (365, 204, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (366, 204, 10, 12, 1, 120.00, 120.00);
INSERT INTO public.sale_items VALUES (367, 205, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (368, 205, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (369, 205, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (370, 206, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (371, 206, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (372, 207, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (373, 208, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (374, 209, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (375, 210, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (376, 211, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (377, 212, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (378, 212, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (379, 213, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (380, 213, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (381, 213, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (382, 214, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (383, 215, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (384, 216, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (385, 216, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (386, 216, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (387, 217, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (388, 217, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (389, 218, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (390, 218, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (391, 219, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (392, 219, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (393, 220, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (394, 221, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (395, 221, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (396, 222, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (397, 223, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (398, 224, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (399, 225, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (400, 225, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (401, 225, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (402, 226, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (403, 226, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (404, 226, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (405, 227, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (406, 228, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (407, 228, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (408, 228, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (409, 229, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (410, 230, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (411, 231, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (412, 231, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (413, 232, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (414, 233, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (415, 234, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (416, 234, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (417, 234, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (418, 235, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (419, 235, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (420, 236, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (421, 237, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (422, 238, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (423, 238, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (424, 238, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (425, 239, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (426, 240, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (427, 241, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (428, 242, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (429, 243, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (430, 243, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (431, 243, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (432, 244, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (433, 244, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (434, 245, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (435, 246, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (436, 247, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (437, 247, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (438, 247, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (439, 248, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (440, 248, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (441, 248, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (442, 249, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (443, 249, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (444, 250, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (445, 250, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (446, 250, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (447, 251, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (448, 252, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (449, 253, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (450, 254, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (451, 254, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (452, 255, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (453, 256, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (454, 256, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (455, 257, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (456, 258, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (457, 258, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (458, 259, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (459, 260, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (460, 260, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (461, 260, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (462, 261, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (463, 261, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (464, 262, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (465, 263, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (466, 263, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (467, 263, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (468, 264, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (469, 265, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (470, 266, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (471, 266, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (472, 267, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (473, 268, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (474, 269, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (475, 269, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (476, 269, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (477, 270, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (478, 270, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (479, 271, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (480, 271, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (481, 271, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (482, 272, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (483, 273, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (484, 273, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (485, 273, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (486, 274, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (487, 275, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (488, 275, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (489, 275, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (490, 276, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (491, 276, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (492, 276, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (493, 277, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (494, 278, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (495, 278, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (496, 279, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (497, 279, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (498, 279, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (499, 280, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (500, 281, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (501, 282, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (502, 282, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (503, 283, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (504, 284, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (505, 285, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (506, 285, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (507, 286, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (508, 287, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (509, 288, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (510, 289, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (511, 290, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (512, 290, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (513, 291, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (514, 291, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (515, 292, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (516, 292, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (517, 293, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (518, 293, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (519, 294, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (520, 294, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (521, 294, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (522, 295, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (523, 296, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (524, 296, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (525, 297, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (526, 298, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (527, 299, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (528, 300, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (529, 300, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (530, 300, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (531, 301, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (532, 301, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (533, 302, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (534, 303, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (535, 303, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (536, 304, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (537, 305, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (538, 305, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (539, 305, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (540, 306, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (541, 307, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (542, 308, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (543, 308, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (544, 308, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (545, 309, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (546, 310, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (547, 311, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (548, 311, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (549, 311, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (550, 312, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (551, 313, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (552, 313, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (553, 314, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (554, 314, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (555, 315, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (556, 316, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (557, 317, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (558, 317, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (559, 318, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (560, 318, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (561, 319, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (562, 320, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (563, 321, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (564, 322, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (565, 322, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (566, 323, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (567, 323, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (568, 324, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (569, 325, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (570, 325, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (571, 326, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (572, 327, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (573, 327, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (574, 328, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (575, 328, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (576, 328, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (577, 329, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (578, 330, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (579, 331, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (580, 332, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (581, 332, 10, 12, 1, 120.00, 120.00);
INSERT INTO public.sale_items VALUES (582, 332, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (583, 333, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (584, 334, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (585, 334, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (586, 335, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (587, 335, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (588, 336, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (589, 337, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (590, 337, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (591, 338, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (592, 338, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (593, 338, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (594, 339, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (595, 340, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (596, 340, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (597, 341, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (598, 341, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (599, 342, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (600, 343, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (601, 344, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (602, 345, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (603, 345, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (604, 345, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (605, 346, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (606, 346, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (607, 346, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (608, 347, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (609, 347, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (610, 347, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (611, 348, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (612, 349, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (613, 350, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (614, 351, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (615, 352, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (616, 352, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (617, 353, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (618, 353, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (619, 353, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (620, 354, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (621, 355, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (622, 355, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (623, 356, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (624, 356, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (625, 356, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (626, 357, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (627, 357, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (628, 358, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (629, 359, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (630, 360, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (631, 361, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (632, 362, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (633, 362, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (634, 362, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (635, 363, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (636, 363, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (637, 363, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (638, 364, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (639, 365, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (640, 366, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (641, 367, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (642, 368, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (643, 369, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (644, 369, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (645, 370, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (646, 371, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (647, 371, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (648, 371, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (649, 372, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (650, 372, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (651, 372, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (652, 373, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (653, 373, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (654, 373, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (655, 374, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (656, 375, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (657, 375, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (658, 375, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (659, 376, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (660, 377, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (661, 377, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (662, 378, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (663, 378, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (664, 379, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (665, 379, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (666, 380, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (667, 380, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (668, 381, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (669, 381, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (670, 382, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (671, 383, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (672, 383, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (673, 383, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (674, 384, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (675, 385, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (676, 385, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (677, 385, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (678, 386, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (679, 386, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (680, 386, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (681, 387, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (682, 388, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (683, 388, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (684, 388, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (685, 389, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (686, 390, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (687, 390, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (688, 391, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (689, 392, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (690, 393, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (691, 394, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (692, 394, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (693, 395, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (694, 395, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (695, 396, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (696, 396, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (697, 397, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (698, 397, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (699, 398, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (700, 399, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (701, 400, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (702, 401, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (703, 401, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (704, 401, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (705, 402, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (706, 403, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (707, 403, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (708, 404, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (709, 404, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (710, 405, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (711, 406, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (712, 406, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (713, 406, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (714, 407, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (715, 408, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (716, 408, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (717, 408, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (718, 409, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (719, 410, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (720, 410, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (721, 410, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (722, 411, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (723, 411, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (724, 412, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (725, 413, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (726, 414, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (727, 414, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (728, 415, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (729, 416, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (730, 417, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (731, 417, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (732, 418, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (733, 419, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (734, 419, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (735, 420, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (736, 420, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (737, 420, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (738, 421, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (739, 422, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (740, 422, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (741, 423, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (742, 423, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (743, 424, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (744, 425, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (745, 426, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (746, 427, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (747, 428, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (748, 429, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (749, 430, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (750, 430, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (751, 431, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (752, 432, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (753, 432, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (754, 433, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (755, 433, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (756, 433, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (757, 434, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (758, 435, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (759, 436, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (760, 436, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (761, 437, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (762, 437, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (763, 437, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (764, 438, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (765, 439, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (766, 440, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (767, 441, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (768, 442, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (769, 442, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (770, 443, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (771, 443, 15, 17, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (772, 444, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (773, 444, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (774, 445, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (775, 446, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (776, 447, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (777, 448, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (778, 449, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (779, 450, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (780, 450, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (781, 450, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (782, 451, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (783, 451, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (784, 452, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (785, 453, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (786, 453, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (787, 453, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (788, 454, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (789, 454, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (790, 455, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (791, 456, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (792, 456, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (793, 456, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (794, 457, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (795, 457, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (796, 458, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (797, 458, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (798, 459, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (799, 460, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (800, 460, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (801, 461, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (802, 461, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (803, 461, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (804, 462, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (805, 462, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (806, 463, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (807, 464, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (808, 465, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (809, 466, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (810, 466, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (811, 466, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (812, 467, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (813, 467, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (814, 467, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (815, 468, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (816, 469, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (817, 470, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (818, 470, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (819, 470, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (820, 471, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (821, 472, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (822, 472, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (823, 473, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (824, 474, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (825, 474, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (826, 475, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (827, 475, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (828, 476, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (829, 476, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (830, 476, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (831, 477, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (832, 477, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (833, 478, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (834, 478, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (835, 479, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (836, 480, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (837, 480, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (838, 481, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (839, 481, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (840, 481, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (841, 482, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (842, 482, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (843, 483, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (844, 484, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (845, 485, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (846, 485, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (847, 486, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (848, 487, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (849, 488, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (850, 488, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (851, 489, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (852, 489, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (853, 490, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (854, 490, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (855, 491, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (856, 491, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (857, 492, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (858, 493, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (859, 493, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (860, 493, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (861, 494, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (862, 494, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (863, 494, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (864, 495, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (865, 495, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (866, 495, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (867, 496, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (868, 496, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (869, 496, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (870, 497, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (871, 497, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (872, 498, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (873, 499, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (874, 500, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (875, 501, 11, 13, 2, 16.00, 32.00);
INSERT INTO public.sale_items VALUES (876, 501, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (877, 501, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (878, 502, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (879, 502, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (880, 502, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (881, 503, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (882, 504, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (883, 504, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (884, 505, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (885, 505, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (886, 506, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (887, 506, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (888, 507, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (889, 507, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (890, 507, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (891, 508, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (892, 509, 10, 12, 1, 120.00, 120.00);
INSERT INTO public.sale_items VALUES (893, 510, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (894, 511, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (895, 512, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (896, 512, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (897, 513, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (898, 513, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (899, 513, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (900, 514, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (901, 515, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (902, 515, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (903, 515, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (904, 516, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (905, 517, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (906, 518, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (907, 518, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (908, 518, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (909, 519, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (910, 519, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (911, 519, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (912, 520, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (913, 520, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (914, 521, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (915, 522, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (916, 523, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (917, 524, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (918, 524, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (919, 524, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (920, 525, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (921, 525, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (922, 526, 10, 12, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (923, 526, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (924, 526, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (925, 527, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (926, 528, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (927, 528, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (928, 529, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (929, 530, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (930, 531, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (931, 532, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (932, 533, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (933, 534, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (934, 534, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (935, 535, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (936, 536, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (937, 537, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (938, 537, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (939, 537, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (940, 538, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (941, 539, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (942, 539, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (943, 539, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (944, 540, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (945, 540, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (946, 541, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (947, 542, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (948, 543, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (949, 544, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (950, 544, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (951, 545, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (952, 546, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (953, 547, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (954, 548, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (955, 548, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (956, 548, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (957, 549, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (958, 549, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (959, 549, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (960, 550, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (961, 551, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (962, 551, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (963, 552, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (964, 552, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (965, 553, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (966, 554, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (967, 555, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (968, 555, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (969, 556, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (970, 556, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (971, 557, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (972, 558, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (973, 558, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (974, 559, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (975, 560, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (976, 560, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (977, 560, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (978, 561, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (979, 562, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (980, 563, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (981, 564, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (982, 564, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (983, 564, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (984, 565, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (985, 565, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (986, 566, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (987, 566, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (988, 566, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (989, 567, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (990, 568, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (991, 569, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (992, 570, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (993, 571, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (994, 571, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (995, 571, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (996, 572, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (997, 573, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (998, 573, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (999, 574, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1000, 575, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1001, 575, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1002, 575, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1003, 576, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1004, 577, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1005, 578, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1006, 579, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1007, 580, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1008, 581, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1009, 581, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1010, 582, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1011, 582, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1012, 582, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1013, 583, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1014, 583, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1015, 584, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1016, 585, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1017, 585, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1018, 586, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1019, 587, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1020, 587, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1021, 588, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1022, 589, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1023, 589, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1024, 590, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1025, 591, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1026, 592, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1027, 593, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1028, 594, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1029, 595, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1030, 596, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1031, 596, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1032, 596, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1033, 597, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1034, 597, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1035, 597, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1036, 598, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1037, 598, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1038, 598, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1039, 599, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1040, 599, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1041, 600, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1042, 601, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1043, 601, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1044, 602, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1045, 602, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1046, 602, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1047, 603, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1048, 604, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1049, 604, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1050, 604, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1051, 605, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1052, 605, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1053, 605, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1054, 606, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1055, 607, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1056, 607, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1057, 607, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1058, 608, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1059, 609, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1060, 610, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1061, 611, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1062, 612, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1063, 613, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1064, 614, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1065, 615, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1066, 616, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1067, 617, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1068, 617, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1069, 617, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1070, 618, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1071, 618, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1072, 618, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1073, 619, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1074, 620, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1075, 620, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1076, 620, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1077, 621, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1078, 621, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1079, 622, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (1080, 622, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1081, 623, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (1082, 623, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1083, 624, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (1084, 625, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1085, 626, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1086, 627, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1087, 627, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1088, 627, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1089, 628, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1090, 629, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1091, 630, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1092, 630, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1093, 631, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1094, 632, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1095, 632, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1096, 632, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1097, 633, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1098, 634, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1099, 635, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (1100, 636, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1101, 637, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1102, 637, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1103, 637, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1104, 638, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1105, 638, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1106, 638, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1107, 639, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1108, 640, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1109, 641, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1110, 641, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1111, 642, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1112, 643, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1113, 644, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1114, 645, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1115, 646, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1116, 646, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1117, 646, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1118, 647, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1119, 648, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1120, 648, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1121, 648, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1122, 649, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1123, 649, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1124, 650, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1125, 651, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1126, 652, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1127, 653, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1128, 654, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1129, 655, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1130, 655, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1131, 655, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1132, 656, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1133, 657, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1134, 657, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1135, 658, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1136, 659, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1137, 659, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1138, 660, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1139, 661, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1140, 662, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1141, 662, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (1142, 662, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1143, 663, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (1144, 664, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1145, 664, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1146, 665, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1147, 665, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1148, 665, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1149, 666, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1150, 666, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1151, 667, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1152, 667, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1153, 667, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1154, 668, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1155, 668, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (1156, 668, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1157, 669, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1158, 670, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1159, 671, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1160, 671, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1161, 672, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1162, 673, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1163, 674, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1164, 674, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1165, 675, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1166, 676, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1167, 677, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1168, 678, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1169, 679, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1170, 680, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1171, 681, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1172, 681, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1173, 681, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1174, 682, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1175, 683, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1176, 683, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (1177, 684, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1178, 685, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (1179, 685, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1180, 686, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1181, 686, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1182, 686, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (1183, 687, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1184, 687, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (1185, 688, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1186, 688, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1187, 689, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1188, 690, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1189, 691, 7, 9, 1, 195.00, 195.00);
INSERT INTO public.sale_items VALUES (1190, 691, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1191, 692, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1192, 693, 1, 1, 5, 9.00, 45.00);
INSERT INTO public.sale_items VALUES (1193, 693, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (1194, 693, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1195, 694, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1196, 695, 11, 13, 3, 16.00, 48.00);
INSERT INTO public.sale_items VALUES (1197, 695, 10, 12, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1198, 695, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1199, 696, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1200, 697, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1201, 698, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1202, 699, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1203, 699, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1204, 700, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1205, 700, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1206, 700, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1207, 701, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1208, 701, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1209, 702, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1210, 703, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1211, 703, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1212, 704, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1213, 705, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1214, 705, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1215, 705, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1216, 706, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1217, 707, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1218, 707, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1219, 708, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1220, 708, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1221, 708, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1222, 709, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1223, 710, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1224, 710, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1225, 710, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1226, 711, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1227, 712, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1228, 713, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1229, 713, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1230, 714, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1231, 715, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1232, 716, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1233, 716, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1234, 716, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1235, 717, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1236, 717, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1237, 717, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1238, 718, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1239, 718, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1240, 718, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1241, 719, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1242, 720, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1243, 720, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1244, 720, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1245, 721, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1246, 722, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1247, 723, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1248, 723, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1249, 724, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1250, 725, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1251, 725, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1252, 725, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1253, 726, 10, 12, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (1254, 726, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1255, 726, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1256, 727, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1257, 728, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1258, 728, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1259, 729, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1260, 730, 10, 12, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (1261, 731, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1262, 731, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1263, 731, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1264, 732, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1265, 733, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1266, 733, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1267, 734, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1268, 735, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1269, 735, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1270, 735, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1271, 736, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1272, 737, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1273, 738, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1274, 739, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1275, 740, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1276, 741, 16, 18, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1277, 742, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1278, 743, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1279, 743, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1280, 744, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1281, 744, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1282, 745, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (1283, 746, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1284, 747, 9, 11, 3, 28.00, 84.00);
INSERT INTO public.sale_items VALUES (1285, 748, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1286, 748, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1287, 749, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1288, 749, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1289, 750, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1290, 751, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1291, 751, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1292, 751, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1293, 752, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1294, 753, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1295, 754, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1296, 754, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1297, 755, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1298, 755, 1, 1, 6, 9.00, 54.00);
INSERT INTO public.sale_items VALUES (1299, 756, 2, 3, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1300, 757, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1301, 758, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1302, 759, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1303, 759, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1304, 759, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1305, 760, 4, 5, 2, 420.00, 840.00);
INSERT INTO public.sale_items VALUES (1306, 760, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1307, 761, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1308, 762, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1309, 762, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1310, 763, 3, 4, 2, 130.00, 260.00);
INSERT INTO public.sale_items VALUES (1311, 764, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1312, 764, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1313, 764, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1314, 765, 11, 13, 5, 16.00, 80.00);
INSERT INTO public.sale_items VALUES (1315, 765, 5, 7, 1, 165.00, 165.00);
INSERT INTO public.sale_items VALUES (1316, 765, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1317, 766, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1318, 767, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1319, 767, 19, 22, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1320, 767, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1321, 768, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1322, 769, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1323, 769, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1324, 770, 14, 16, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1325, 770, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1326, 771, 10, 12, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (1327, 772, 12, 14, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1328, 773, 18, 21, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1329, 773, 6, 8, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1330, 774, 1, 1, 7, 9.00, 63.00);
INSERT INTO public.sale_items VALUES (1331, 775, 17, 19, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1332, 776, 4, 5, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1333, 777, 3, 4, 1, 130.00, 130.00);
INSERT INTO public.sale_items VALUES (1334, 778, 13, 15, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1335, 779, 9, 11, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1336, 780, 7, 9, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1337, 780, 2, 3, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1338, 780, 10, 12, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1339, 781, 5, 7, 2, 165.00, 330.00);
INSERT INTO public.sale_items VALUES (1340, 782, 14, 16, 2, 240.00, 480.00);
INSERT INTO public.sale_items VALUES (1341, 783, 12, 14, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1342, 783, 11, 13, 4, 16.00, 64.00);
INSERT INTO public.sale_items VALUES (1343, 784, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1344, 785, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1345, 786, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1346, 787, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1347, 787, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1348, 787, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1349, 788, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1350, 789, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1351, 790, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1352, 791, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1353, 792, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1354, 792, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1355, 792, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1356, 793, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1357, 794, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1358, 795, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1359, 796, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1360, 797, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1361, 797, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1362, 797, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1363, 798, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1364, 798, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1365, 798, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1366, 799, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1367, 799, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1368, 800, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1369, 801, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1370, 801, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1371, 801, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1372, 802, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1373, 802, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1374, 802, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1375, 803, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1376, 803, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1377, 804, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1378, 804, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1379, 805, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1380, 805, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1381, 806, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1382, 807, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1383, 807, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1384, 808, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1385, 809, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1386, 810, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1387, 811, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1388, 811, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1389, 812, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1390, 812, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1391, 812, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1392, 813, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1393, 814, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1394, 815, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1395, 815, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1396, 816, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1397, 817, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1398, 818, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1399, 818, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1400, 819, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1401, 819, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1402, 819, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1403, 820, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1404, 821, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1405, 822, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1406, 822, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1407, 823, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1408, 823, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1409, 824, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1410, 825, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1411, 825, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1412, 825, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1413, 826, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1414, 827, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1415, 828, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1416, 828, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1417, 828, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1418, 829, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1419, 829, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1420, 830, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1421, 831, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1422, 832, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1423, 832, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1424, 833, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1425, 833, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1426, 834, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1427, 834, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1428, 835, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1429, 836, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1430, 837, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1431, 837, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1432, 837, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1433, 838, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1434, 838, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1435, 839, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1436, 839, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1437, 840, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1438, 840, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1439, 841, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1440, 841, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1441, 842, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1442, 843, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1443, 844, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1444, 845, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1445, 846, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1446, 847, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1447, 848, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1448, 849, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1449, 850, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1450, 851, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1451, 851, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1452, 851, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1453, 852, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1454, 853, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1455, 853, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1456, 854, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1457, 854, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1458, 855, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1459, 856, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1460, 857, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1461, 858, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1462, 858, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1463, 858, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1464, 859, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1465, 860, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1466, 861, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1467, 861, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1468, 861, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1469, 862, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1470, 863, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1471, 863, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1472, 864, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1473, 865, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1474, 865, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1475, 866, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1476, 867, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1477, 867, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1478, 868, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1479, 869, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1480, 869, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1481, 869, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1482, 870, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1483, 870, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1484, 870, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1485, 871, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1486, 872, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1487, 872, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1488, 872, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1489, 873, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1490, 873, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1491, 873, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1492, 874, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1493, 874, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1494, 875, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1495, 875, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1496, 875, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1497, 876, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1498, 877, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1499, 878, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1500, 878, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1501, 878, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1502, 879, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1503, 879, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1504, 879, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1505, 880, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1506, 881, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1507, 881, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1508, 882, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1509, 882, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1510, 882, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1511, 883, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1512, 884, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1513, 884, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1514, 885, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1515, 886, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1516, 887, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1517, 887, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1518, 888, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1519, 888, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1520, 888, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1521, 889, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1522, 890, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1523, 890, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1524, 891, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1525, 892, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1526, 893, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1527, 893, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1528, 894, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1529, 895, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1530, 896, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1531, 897, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1532, 898, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1533, 898, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1534, 898, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1535, 899, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1536, 900, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1537, 901, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1538, 901, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1539, 902, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1540, 903, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1541, 904, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1542, 905, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1543, 905, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1544, 906, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1545, 907, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1546, 907, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1547, 908, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1548, 909, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1549, 909, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1550, 910, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1551, 911, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1552, 912, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1553, 912, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1554, 913, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1555, 913, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1556, 913, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1557, 914, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1558, 915, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1559, 915, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1560, 915, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1561, 916, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1562, 917, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1563, 917, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1564, 918, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1565, 919, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1566, 919, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1567, 919, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1568, 920, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1569, 920, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1570, 921, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1571, 921, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1572, 922, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1573, 922, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1574, 923, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1575, 923, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1576, 924, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1577, 925, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1578, 926, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1579, 926, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1580, 927, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1581, 927, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1582, 928, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1583, 928, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1584, 928, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1585, 929, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1586, 929, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1587, 929, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1588, 930, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1589, 931, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1590, 932, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1591, 933, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1592, 934, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1593, 934, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1594, 934, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1595, 935, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1596, 936, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1597, 936, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1598, 936, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1599, 937, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1600, 938, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1601, 939, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1602, 939, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1603, 939, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1604, 940, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1605, 941, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1606, 942, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1607, 942, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1608, 943, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1609, 944, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1610, 945, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1611, 946, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1612, 947, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1613, 948, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1614, 949, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1615, 949, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1616, 949, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1617, 950, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1618, 951, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1619, 951, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1620, 952, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1621, 953, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1622, 954, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1623, 955, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1624, 956, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1625, 957, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1626, 957, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1627, 958, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1628, 959, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1629, 960, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1630, 960, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1631, 961, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1632, 961, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1633, 961, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1634, 962, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1635, 962, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1636, 962, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1637, 963, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1638, 963, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1639, 963, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1640, 964, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1641, 965, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1642, 965, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1643, 966, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1644, 966, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1645, 966, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1646, 967, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1647, 968, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1648, 968, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1649, 969, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1650, 970, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1651, 971, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1652, 971, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1653, 971, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1654, 972, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1655, 973, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1656, 974, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1657, 974, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1658, 974, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1659, 975, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1660, 975, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1661, 976, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1662, 977, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1663, 978, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1664, 978, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1665, 978, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1666, 979, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1667, 980, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1668, 981, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1669, 982, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1670, 982, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1671, 982, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1672, 983, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1673, 984, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1674, 985, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1675, 985, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1676, 986, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1677, 986, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1678, 987, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1679, 988, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1680, 989, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1681, 989, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1682, 990, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1683, 990, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1684, 991, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1685, 992, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1686, 993, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1687, 993, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1688, 993, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1689, 994, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1690, 995, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1691, 996, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1692, 997, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1693, 998, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1694, 999, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1695, 999, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1696, 999, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1697, 1000, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1698, 1001, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1699, 1001, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1700, 1002, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1701, 1003, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1702, 1003, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1703, 1003, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1704, 1004, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1705, 1004, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1706, 1005, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1707, 1005, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1708, 1006, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1709, 1007, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1710, 1008, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1711, 1009, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1712, 1010, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1713, 1011, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1714, 1011, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1715, 1011, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1716, 1012, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1717, 1013, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1718, 1013, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1719, 1014, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1720, 1014, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1721, 1014, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1722, 1015, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1723, 1016, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1724, 1017, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1725, 1017, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1726, 1018, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1727, 1018, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1728, 1018, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1729, 1019, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1730, 1020, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1731, 1020, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1732, 1021, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1733, 1022, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1734, 1023, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1735, 1024, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1736, 1024, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1737, 1024, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1738, 1025, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1739, 1025, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1740, 1025, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1741, 1026, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1742, 1026, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1743, 1026, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1744, 1027, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1745, 1028, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1746, 1029, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1747, 1030, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1748, 1031, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1749, 1032, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1750, 1032, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1751, 1032, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1752, 1033, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1753, 1033, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1754, 1033, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1755, 1034, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1756, 1035, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1757, 1035, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1758, 1035, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1759, 1036, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1760, 1036, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1761, 1037, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1762, 1038, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1763, 1038, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1764, 1039, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1765, 1040, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1766, 1041, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1767, 1042, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1768, 1042, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1769, 1043, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1770, 1043, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1771, 1044, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1772, 1045, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1773, 1046, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1774, 1047, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1775, 1048, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1776, 1048, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1777, 1048, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1778, 1049, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1779, 1050, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1780, 1050, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1781, 1050, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1782, 1051, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1783, 1052, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1784, 1052, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1785, 1052, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1786, 1053, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1787, 1053, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1788, 1053, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1789, 1054, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1790, 1055, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1791, 1056, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1792, 1057, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1793, 1057, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1794, 1058, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1795, 1059, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1796, 1059, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1797, 1060, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1798, 1060, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1799, 1060, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1800, 1061, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1801, 1061, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1802, 1061, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1803, 1062, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1804, 1062, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1805, 1063, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1806, 1064, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1807, 1064, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1808, 1064, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1809, 1065, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1810, 1066, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1811, 1066, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1812, 1066, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1813, 1067, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1814, 1067, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1815, 1067, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1816, 1068, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1817, 1068, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1818, 1069, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1819, 1069, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1820, 1069, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1821, 1070, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1822, 1071, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1823, 1072, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1824, 1073, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1825, 1073, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1826, 1073, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1827, 1074, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1828, 1075, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1829, 1076, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1830, 1076, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1831, 1077, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1832, 1078, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1833, 1079, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1834, 1079, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1835, 1079, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1836, 1080, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1837, 1080, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1838, 1080, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1839, 1081, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1840, 1082, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1841, 1082, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1842, 1082, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1843, 1083, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1844, 1084, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1845, 1084, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1846, 1085, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1847, 1085, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1848, 1086, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1849, 1087, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1850, 1088, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1851, 1089, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1852, 1089, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1853, 1090, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1854, 1090, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1855, 1091, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1856, 1091, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1857, 1092, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1858, 1093, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1859, 1094, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1860, 1095, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1861, 1096, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1862, 1097, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1863, 1097, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1864, 1097, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1865, 1098, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1866, 1099, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1867, 1099, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1868, 1099, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1869, 1100, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1870, 1101, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1871, 1101, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1872, 1101, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (1873, 1102, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1874, 1103, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1875, 1104, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1876, 1105, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1877, 1105, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1878, 1105, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1879, 1106, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1880, 1106, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1881, 1107, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1882, 1107, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1883, 1107, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1884, 1108, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1885, 1109, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1886, 1109, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1887, 1110, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1888, 1111, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1889, 1112, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1890, 1112, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1891, 1113, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1892, 1113, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1893, 1114, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1894, 1115, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1895, 1115, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1896, 1115, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1897, 1116, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1898, 1117, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1899, 1117, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1900, 1117, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1901, 1118, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1902, 1118, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1903, 1119, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1904, 1119, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (1905, 1120, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1906, 1121, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1907, 1121, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1908, 1121, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1909, 1122, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1910, 1122, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1911, 1122, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1912, 1123, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1913, 1124, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1914, 1125, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1915, 1126, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1916, 1127, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1917, 1127, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1918, 1127, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1919, 1128, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1920, 1128, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1921, 1129, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1922, 1129, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1923, 1130, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1924, 1131, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1925, 1132, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1926, 1132, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1927, 1133, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1928, 1133, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1929, 1134, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1930, 1135, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1931, 1136, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1932, 1137, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1933, 1137, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1934, 1138, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1935, 1138, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1936, 1139, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1937, 1139, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1938, 1140, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1939, 1140, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1940, 1140, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1941, 1141, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1942, 1142, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1943, 1142, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1944, 1142, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (1945, 1143, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1946, 1143, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1947, 1144, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1948, 1144, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1949, 1145, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1950, 1145, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1951, 1146, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1952, 1146, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1953, 1147, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1954, 1148, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (1955, 1149, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1956, 1149, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1957, 1149, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1958, 1150, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1959, 1151, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1960, 1151, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1961, 1151, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1962, 1152, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1963, 1153, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1964, 1153, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1965, 1154, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1966, 1155, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1967, 1155, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1968, 1156, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1969, 1156, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (1970, 1157, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1971, 1157, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1972, 1158, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1973, 1159, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1974, 1160, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (1975, 1160, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1976, 1160, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (1977, 1161, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1978, 1162, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (1979, 1163, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (1980, 1163, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1981, 1163, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1982, 1164, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1983, 1165, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (1984, 1165, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1985, 1166, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (1986, 1167, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1987, 1167, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1988, 1167, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (1989, 1168, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (1990, 1168, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (1991, 1168, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (1992, 1169, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (1993, 1170, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (1994, 1171, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (1995, 1172, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (1996, 1173, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (1997, 1173, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (1998, 1174, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (1999, 1175, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2000, 1176, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2001, 1177, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2002, 1177, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2003, 1177, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2004, 1178, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2005, 1179, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2006, 1180, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2007, 1180, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2008, 1180, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2009, 1181, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2010, 1181, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2011, 1182, 16, 39, 1, 650.00, 650.00);
INSERT INTO public.sale_items VALUES (2012, 1183, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2013, 1183, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2014, 1184, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2015, 1184, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2016, 1185, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2017, 1186, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2018, 1187, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2019, 1187, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2020, 1187, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2021, 1188, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2022, 1188, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2023, 1188, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2024, 1189, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2025, 1189, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2026, 1190, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2027, 1191, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2028, 1191, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2029, 1192, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2030, 1192, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2031, 1193, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2032, 1193, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2033, 1193, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2034, 1194, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2035, 1195, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2036, 1196, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2037, 1197, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2038, 1197, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2039, 1197, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2040, 1198, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2041, 1199, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2042, 1200, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2043, 1201, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2044, 1201, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2045, 1201, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2046, 1202, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2047, 1203, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2048, 1203, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2049, 1203, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2050, 1204, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (2051, 1204, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2052, 1204, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2053, 1205, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2054, 1206, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2055, 1207, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2056, 1208, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2057, 1209, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2058, 1209, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2059, 1209, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2060, 1210, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2061, 1211, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2062, 1212, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2063, 1213, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2064, 1214, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2065, 1215, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2066, 1216, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2067, 1217, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2068, 1217, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2069, 1218, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2070, 1218, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2071, 1219, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2072, 1219, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2073, 1220, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2074, 1220, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2075, 1221, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2076, 1222, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2077, 1223, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2078, 1224, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2079, 1225, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2080, 1226, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2081, 1227, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2082, 1228, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2083, 1229, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2084, 1230, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2085, 1231, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2086, 1232, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2087, 1233, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2088, 1234, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2089, 1234, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2090, 1235, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2091, 1236, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2092, 1236, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2093, 1237, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2094, 1237, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2095, 1238, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2096, 1239, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2097, 1240, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2098, 1241, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2099, 1242, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2100, 1242, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2101, 1243, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2102, 1244, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2103, 1245, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2104, 1246, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2105, 1247, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2106, 1247, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2107, 1248, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2108, 1248, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2109, 1248, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2110, 1249, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2111, 1249, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2112, 1249, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2113, 1250, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2114, 1250, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2115, 1251, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2116, 1251, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2117, 1252, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2118, 1252, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2119, 1252, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2120, 1253, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2121, 1254, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2122, 1255, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2123, 1255, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2124, 1255, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2125, 1256, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2126, 1256, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2127, 1257, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2128, 1258, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2129, 1258, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2130, 1258, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2131, 1259, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2132, 1259, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2133, 1260, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (2134, 1261, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2135, 1261, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2136, 1262, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2137, 1263, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2138, 1263, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2139, 1263, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2140, 1264, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2141, 1264, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2142, 1265, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2143, 1266, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2144, 1266, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2145, 1267, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2146, 1268, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2147, 1269, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2148, 1269, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2149, 1270, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2150, 1271, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2151, 1272, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2152, 1273, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2153, 1273, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2154, 1274, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2155, 1274, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2156, 1274, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2157, 1275, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2158, 1276, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2159, 1276, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2160, 1277, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2161, 1278, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2162, 1278, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2163, 1278, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2164, 1279, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2165, 1280, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2166, 1280, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2167, 1281, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2168, 1281, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2169, 1282, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2170, 1283, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2171, 1283, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2172, 1284, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2173, 1285, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2174, 1286, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2175, 1287, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2176, 1287, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2177, 1288, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2178, 1289, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2179, 1290, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2180, 1290, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2181, 1291, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2182, 1291, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2183, 1291, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2184, 1292, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2185, 1293, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2186, 1294, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2187, 1294, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2188, 1295, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2189, 1296, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2190, 1297, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2191, 1298, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2192, 1299, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2193, 1300, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2194, 1300, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2195, 1300, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2196, 1301, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2197, 1302, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2198, 1303, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2199, 1304, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2200, 1305, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2201, 1306, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2202, 1306, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2203, 1307, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2204, 1308, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2205, 1308, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2206, 1308, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2207, 1309, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2208, 1310, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2209, 1310, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2210, 1311, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2211, 1311, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2212, 1311, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2213, 1312, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2214, 1313, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (2215, 1314, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2216, 1315, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2217, 1316, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2218, 1317, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2219, 1318, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2220, 1319, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2221, 1319, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2222, 1319, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2223, 1320, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2224, 1321, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2225, 1322, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2226, 1323, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2227, 1323, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2228, 1324, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2229, 1325, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2230, 1326, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2231, 1327, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2232, 1328, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2233, 1329, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2234, 1329, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2235, 1329, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2236, 1330, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2237, 1331, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2238, 1331, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2239, 1331, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2240, 1332, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2241, 1333, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2242, 1334, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2243, 1335, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2244, 1336, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2245, 1336, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2246, 1337, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2247, 1338, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2248, 1339, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2249, 1339, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2250, 1340, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2251, 1340, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2252, 1340, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2253, 1341, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2254, 1342, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2255, 1342, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2256, 1342, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2257, 1343, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2258, 1344, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2259, 1345, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2260, 1346, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2261, 1347, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2262, 1347, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2263, 1348, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2264, 1348, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2265, 1349, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2266, 1350, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2267, 1351, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2268, 1352, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2269, 1352, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2270, 1352, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2271, 1353, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2272, 1353, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2273, 1353, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2274, 1354, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2275, 1354, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2276, 1355, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2277, 1356, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2278, 1357, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2279, 1358, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2280, 1358, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2281, 1359, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2282, 1359, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2283, 1360, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2284, 1361, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2285, 1361, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2286, 1362, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2287, 1362, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2288, 1363, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2289, 1363, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2290, 1364, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (2291, 1365, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2292, 1365, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2293, 1366, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2294, 1366, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2295, 1367, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2296, 1368, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2297, 1368, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2298, 1369, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2299, 1370, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2300, 1370, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2301, 1371, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2302, 1372, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2303, 1372, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2304, 1373, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2305, 1373, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2306, 1374, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2307, 1374, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2308, 1374, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2309, 1375, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2310, 1376, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2311, 1376, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2312, 1377, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2313, 1377, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2314, 1377, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2315, 1378, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2316, 1379, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2317, 1379, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2318, 1379, 12, 35, 2, 215.00, 430.00);
INSERT INTO public.sale_items VALUES (2319, 1380, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2320, 1381, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2321, 1381, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2322, 1381, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2323, 1382, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2324, 1383, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2325, 1384, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2326, 1384, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2327, 1385, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2328, 1386, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2329, 1386, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2330, 1386, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2331, 1387, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2332, 1388, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2333, 1389, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2334, 1389, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2335, 1389, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2336, 1390, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2337, 1391, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2338, 1391, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2339, 1392, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2340, 1392, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2341, 1392, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2342, 1393, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2343, 1393, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2344, 1394, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2345, 1395, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2346, 1396, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2347, 1397, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2348, 1397, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2349, 1398, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2350, 1399, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2351, 1399, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2352, 1399, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2353, 1400, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2354, 1401, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2355, 1401, 6, 29, 2, 95.00, 190.00);
INSERT INTO public.sale_items VALUES (2356, 1401, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2357, 1402, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2358, 1403, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2359, 1403, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2360, 1404, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2361, 1405, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2362, 1406, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2363, 1406, 7, 30, 2, 195.00, 390.00);
INSERT INTO public.sale_items VALUES (2364, 1407, 15, 38, 1, 540.00, 540.00);
INSERT INTO public.sale_items VALUES (2365, 1408, 1, 24, 3, 9.00, 27.00);
INSERT INTO public.sale_items VALUES (2366, 1408, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2367, 1408, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2368, 1409, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2369, 1409, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2370, 1409, 10, 33, 2, 120.00, 240.00);
INSERT INTO public.sale_items VALUES (2371, 1410, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2372, 1411, 9, 32, 4, 28.00, 112.00);
INSERT INTO public.sale_items VALUES (2373, 1411, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2374, 1412, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2375, 1413, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2376, 1414, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2377, 1414, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2378, 1415, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2379, 1416, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2380, 1416, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2381, 1417, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2382, 1418, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2383, 1419, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2384, 1420, 2, 26, 2, 13.00, 26.00);
INSERT INTO public.sale_items VALUES (2385, 1421, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2386, 1421, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2387, 1422, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2388, 1422, 20, 42, 1, 360.00, 360.00);
INSERT INTO public.sale_items VALUES (2389, 1422, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2390, 1423, 10, 33, 4, 120.00, 480.00);
INSERT INTO public.sale_items VALUES (2391, 1424, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2392, 1425, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2393, 1425, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2394, 1426, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2395, 1426, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2396, 1426, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2397, 1427, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2398, 1428, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2399, 1429, 4, 27, 1, 420.00, 420.00);
INSERT INTO public.sale_items VALUES (2400, 1430, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2401, 1431, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2402, 1431, 18, 40, 1, 260.00, 260.00);
INSERT INTO public.sale_items VALUES (2403, 1431, 12, 35, 1, 215.00, 215.00);
INSERT INTO public.sale_items VALUES (2404, 1432, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2405, 1433, 1, 24, 4, 9.00, 36.00);
INSERT INTO public.sale_items VALUES (2406, 1433, 10, 33, 3, 120.00, 360.00);
INSERT INTO public.sale_items VALUES (2407, 1434, 8, 31, 1, 450.00, 450.00);
INSERT INTO public.sale_items VALUES (2408, 1434, 2, 26, 3, 13.00, 39.00);
INSERT INTO public.sale_items VALUES (2409, 1435, 6, 29, 1, 95.00, 95.00);
INSERT INTO public.sale_items VALUES (2410, 1435, 14, 37, 1, 240.00, 240.00);
INSERT INTO public.sale_items VALUES (2411, 1435, 9, 32, 5, 28.00, 140.00);
INSERT INTO public.sale_items VALUES (2412, 1436, 7, 30, 3, 195.00, 585.00);
INSERT INTO public.sale_items VALUES (2413, 1436, 13, 36, 1, 3400.00, 3400.00);
INSERT INTO public.sale_items VALUES (2414, 1436, 12, 35, 1, 215.00, 215.00);


--
-- Data for Name: sales; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.sales VALUES (1, 'INV-20260918-0001', 'wg6JlSwJsoTSFaJU49uuQI0gd6J0N3jr', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-18 04:57:00', 603.00, 0.00, 0.00, 603.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (2, 'INV-20260918-0002', 'WSu2VkPiQ-I9rxfNHNa4lb4srCXdujMK', 3, 1, NULL, 0, 0, 0.00, 1, 1, 2, '2026-09-18 05:21:00', 151.00, 0.00, 0.00, 151.00, 'card', 'completed');
INSERT INTO public.sales VALUES (3, 'INV-20260918-0003', 'HC33ySOl4jo4DnPAr1-9bLV-MKFE1To4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-18 06:46:00', 645.00, 0.00, 0.00, 645.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (4, 'INV-20260918-0004', '6-9qtF-FIyTZKcY_SJr3JDLb8cjyKdxD', 2, 1, NULL, 0, 0, 0.00, 8, 8, 2, '2026-09-18 08:36:00', 880.00, 0.00, 0.00, 880.00, 'online', 'completed');
INSERT INTO public.sales VALUES (5, 'INV-20260918-0005', 'oHn2Xz6BubtJxTn-UpiYKOFvmLhTeCQI', 3, 1, NULL, 1, 0, 0.00, 8, 9, 2, '2026-09-18 09:52:00', 888.00, 44.40, 0.00, 843.60, 'cash', 'completed');
INSERT INTO public.sales VALUES (6, 'INV-20260918-0006', 'EvdODdKrQ4rlAMFLWzGD9h7FqxltTJqZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-18 10:27:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (7, 'INV-20260918-0007', 'ogetbuKpwoRC9lm56sRpDlZ5l8cLD5tF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-18 13:51:00', 500.00, 25.00, 0.00, 475.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (8, 'INV-20260918-0008', 'oS9dg6D1oyln6gWfvmPHAcCqHQrajvYL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-18 14:23:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (9, 'INV-20260919-0001', 'MTLfzwQtaluvuabbXAVpmMcKhHDsmpyw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 05:10:00', 950.00, 0.00, 0.00, 950.00, 'online', 'completed');
INSERT INTO public.sales VALUES (10, 'INV-20260919-0002', 'oSZHkZZ1U-X2MgTsqZf4D2oOFZtlemvH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 08:05:00', 263.00, 0.00, 0.00, 263.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (11, 'INV-20260919-0003', 'ZvkqXvd1Dx2Rh0_8BRlO-MwEmfGoTvMw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 09:00:00', 54.00, 2.70, 0.00, 51.30, 'cash', 'completed');
INSERT INTO public.sales VALUES (12, 'INV-20260919-0004', 'OwEV-BbnvyQB0nJPWgxF6hjMg9eOF9gS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 12:32:00', 335.00, 0.00, 0.00, 335.00, 'card', 'completed');
INSERT INTO public.sales VALUES (13, 'INV-20260919-0005', 'h1xY8wyy9tN1OdBVsZlbi8xhn9SNKd3X', 2, 1, NULL, 8, 0, 0.00, 0, 8, 2, '2026-09-19 13:12:00', 26.00, 0.00, 0.00, 26.00, 'card', 'completed');
INSERT INTO public.sales VALUES (14, 'INV-20260919-0006', 'XKGNpmr7BrcD3NGzaDobQgt3tMZC2TUo', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 13:22:00', 850.00, 0.00, 0.00, 850.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (15, 'INV-20260919-0007', '0-6Jz6-6d13SLuvzz42FBqH_wul6WjvS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 14:13:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (16, 'INV-20260919-0008', '_1gu0OWrj4OHZovGqh4XHB1NOGl3fEG-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-19 14:54:00', 249.00, 0.00, 0.00, 249.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (17, 'INV-20260919-0009', 'bSIvXXrrDgK7t9bC5L6_f5ISzvY9cLfi', 3, 1, NULL, 9, 0, 0.00, 2, 11, 2, '2026-09-19 15:38:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (18, 'INV-20260920-0001', 'oOR-WksJA6gxyihoqqJ6nypFU6H5qb2i', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-20 05:02:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (19, 'INV-20260920-0002', 'w4mySs-oWbvAeEQAZ1E8X7rKKeUqf84e', 3, 1, NULL, 11, 0, 0.00, 0, 11, 1, '2026-09-20 05:17:00', 45.00, 0.00, 0.00, 45.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (20, 'INV-20260920-0003', 'mCI9Ec2eh2_kT9bCWV5vvjqszoL_5rSz', 3, 1, NULL, 11, 0, 0.00, 0, 11, 2, '2026-09-20 05:35:00', 26.00, 0.00, 0.00, 26.00, 'online', 'completed');
INSERT INTO public.sales VALUES (21, 'INV-20260920-0004', 'oot4mVvG1vITxE7p3rj4AdyeL94UUjTL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-20 06:38:00', 370.00, 0.00, 0.00, 370.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (22, 'INV-20260920-0005', 'SPmNbEn1P0lOHyoUeGRaiptIluis19L3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-20 07:14:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (23, 'INV-20260920-0006', 'NUSCmXE-3vDjwXdq5Ln8OflkYjVcp4t0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-20 07:38:00', 1240.00, 0.00, 0.00, 1240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (24, 'INV-20260920-0007', '6Ulwbs7qP1ebCixAjxPlvzON6W070MgF', 3, 1, NULL, 11, 0, 0.00, 4, 15, 2, '2026-09-20 08:31:00', 492.00, 0.00, 0.00, 492.00, 'online', 'completed');
INSERT INTO public.sales VALUES (25, 'INV-20260920-0008', '09OQO31KHdrm_0aJnQY9PbQKvlj03hMP', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-20 11:58:00', 765.00, 0.00, 0.00, 765.00, 'card', 'completed');
INSERT INTO public.sales VALUES (26, 'INV-20260921-0001', 'dG4huxo5HzyKltROeHV6SVD3aeHTXBcG', 3, 1, NULL, 15, 0, 0.00, 2, 17, 1, '2026-09-21 04:42:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (27, 'INV-20260921-0002', 'tETmA4JPC-i77Al2z0E3PCR2uBUgr9gX', 3, 1, NULL, 17, 0, 0.00, 4, 21, 2, '2026-09-21 04:45:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (28, 'INV-20260921-0003', 'eLXjH0dr6sYJOmdyaSw7xPv5QIZIDFZ7', 2, 1, NULL, 8, 0, 0.00, 2, 10, 2, '2026-09-21 07:35:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (29, 'INV-20260921-0004', 'nAAFY5_n12_QHynVsGQ4bKd0HQvLtK5d', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 08:30:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (30, 'INV-20260921-0005', '1sTxn0YcwHGlm8vnbtpj19xPwOIBKoyH', 3, 1, NULL, 21, 0, 0.00, 1, 22, 2, '2026-09-21 08:51:00', 160.00, 0.00, 0.00, 160.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (31, 'INV-20260921-0006', 'Gjitu_kq6E8L1TgHRrpe7dWXvp6JRzdF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 11:32:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (32, 'INV-20260921-0007', 'OA9t4vUI6mJMnfmWat_5T5JZJTYcmxeh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 11:49:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (33, 'INV-20260921-0008', 'uEDeSYBo7UDfFaEPSXBNr08LnDVBsWof', 3, 1, NULL, 22, 0, 0.00, 9, 31, 2, '2026-09-21 12:37:00', 900.00, 0.00, 0.00, 900.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (34, 'INV-20260921-0009', 'm89r12-u6uqjp9x_GnARJqbnFXt9CwCx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 12:38:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (35, 'INV-20260921-0010', 'XKRCEI5F0OzPoXPpkIBKWr17vdzqxmBx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 13:18:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (36, 'INV-20260921-0011', 'TMjVyQBcb4KFQEQfWkrTaqbC-b4uSxgO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 14:19:00', 429.00, 0.00, 0.00, 429.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (37, 'INV-20260921-0012', 'pmzvPkRZAdXwSRjoL7KvzSTiNT4Qs6lv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-21 15:23:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (38, 'INV-20260922-0001', 'xh_6YvwZbn5z4F_loAr66TKhIvpozbF3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-22 07:02:00', 555.00, 27.75, 0.00, 527.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (39, 'INV-20260922-0002', '1Iw8C2UMzGZxBuAEuQzn5JlxlJjlOAvw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-22 08:20:00', 240.00, 12.00, 0.00, 228.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (40, 'INV-20260922-0003', '4Vp2Jxgowaee8348HSDm4q1T0BNmw3U0', 2, 1, NULL, 10, 0, 0.00, 1, 11, 2, '2026-09-22 09:07:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (41, 'INV-20260922-0004', 'wMWBW3kkU_FLyWJ2DdDWop824PLugeS2', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-22 09:21:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (42, 'INV-20260922-0005', '71_Y8bYW7LptcDB4GefCdMCPx_pOVv2X', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-22 09:36:00', 393.00, 0.00, 0.00, 393.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (43, 'INV-20260922-0006', 'lIqLcb--AVXY57jai175PGRMUt54eokH', 2, 1, NULL, 11, 0, 0.00, 8, 19, 2, '2026-09-22 10:12:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (44, 'INV-20260922-0007', '0X4qFjrtr1p5qkEUEgeWlIUMcrWmkYIK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-22 13:27:00', 323.00, 0.00, 0.00, 323.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (45, 'INV-20260922-0008', 'Gv72EoA2ef_2F4GfYzXlXQTkDbmDz-Rw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 15:35:00', 639.00, 0.00, 0.00, 639.00, 'online', 'completed');
INSERT INTO public.sales VALUES (46, 'INV-20260923-0001', 'uD57DNwAEcIzCrCrw0FiTZIgusen-Tch', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-23 06:42:00', 469.00, 0.00, 0.00, 469.00, 'card', 'completed');
INSERT INTO public.sales VALUES (47, 'INV-20260923-0002', 'HDwVAoyFd4ioCUs4zt54HllK1KxVRD1a', 2, 1, NULL, 19, 0, 0.00, 5, 24, 2, '2026-09-23 10:49:00', 548.00, 0.00, 0.00, 548.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (48, 'INV-20260923-0003', 'RvhnR2h7qRSnrsUbtRN7q611OH0OUC6x', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-23 11:04:00', 290.00, 0.00, 0.00, 290.00, 'card', 'completed');
INSERT INTO public.sales VALUES (49, 'INV-20260923-0004', 'j3681W7j-ISNGRKucdzyYp-a6YY_a_rW', 3, 1, NULL, 31, 0, 0.00, 2, 33, 2, '2026-09-23 11:15:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (50, 'INV-20260923-0005', 'qnrG_29gHfIXdmRwTDp5ZAU4_rrcJiaj', 3, 1, NULL, 33, 0, 0.00, 2, 35, 2, '2026-09-23 13:30:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (51, 'INV-20260923-0006', 'BB-6yvYQ52LrSs_KsNOGhxspTrZ3_CMj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-23 14:27:00', 1740.00, 0.00, 0.00, 1740.00, 'card', 'completed');
INSERT INTO public.sales VALUES (52, 'INV-20260923-0007', 'e6ZNwiLjC5PnaQ0oOKCyaeiiq92EG9nN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-23 15:23:00', 765.00, 0.00, 0.00, 765.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (53, 'INV-20260924-0001', '4D6Fbe83jOvzsF8i7I6EMCBKCctKD_C0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-24 04:19:00', 1550.00, 0.00, 0.00, 1550.00, 'card', 'completed');
INSERT INTO public.sales VALUES (54, 'INV-20260924-0002', '7-Wf7gGXL1aRmwQaUX_REycty8ST3zFi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-24 06:49:00', 1065.00, 0.00, 0.00, 1065.00, 'card', 'completed');
INSERT INTO public.sales VALUES (55, 'INV-20260924-0003', '8L9r_sRJHOIWa4EfUq3t1a0cWA5K5zmN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-24 07:06:00', 663.00, 0.00, 0.00, 663.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (56, 'INV-20260924-0004', 'oymVrpt0Fj_xI5qIOrvrUZ5Igt07gJD5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-24 07:44:00', 444.00, 22.20, 0.00, 421.80, 'cash', 'completed');
INSERT INTO public.sales VALUES (57, 'INV-20260924-0005', '4QVR6VEANES2qX_jlKEv2isld30IIJ2-', 3, 1, NULL, 35, 0, 0.00, 3, 38, 2, '2026-09-24 10:28:00', 308.00, 0.00, 0.00, 308.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (58, 'INV-20260924-0006', '6tDb3MNbwy5c9YGrT1BH441cf5XFRzGa', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-24 14:06:00', 932.00, 0.00, 0.00, 932.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (59, 'INV-20260925-0001', 'WtPvIMovOFvcpF3QYsZpx1QMe5-fsyzM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 05:28:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (60, 'INV-20260925-0002', 'OaZ9BssHO25odCOPaseDgNc7lIiBE8YM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 08:24:00', 228.00, 0.00, 0.00, 228.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (61, 'INV-20260925-0003', 'sDTWwCP96FY6AX8Hcx08oJK3yKxdBvlW', 2, 1, NULL, 24, 0, 0.00, 0, 24, 2, '2026-09-25 09:01:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (62, 'INV-20260925-0004', 'IrIrHTuJ2T__ArHUdwwPTTotU0EPBGVx', 3, 1, NULL, 38, 0, 0.00, 12, 50, 2, '2026-09-25 09:44:00', 1255.00, 0.00, 0.00, 1255.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (63, 'INV-20260925-0005', '4-ppSd2flN5SiMIYGJtCL6ujDEEbWgX4', 2, 1, NULL, 24, 0, 0.00, 1, 25, 2, '2026-09-25 11:23:00', 130.00, 0.00, 0.00, 130.00, 'online', 'completed');
INSERT INTO public.sales VALUES (64, 'INV-20260925-0006', '0eyCurGDZshL7Jq2_Hqqybxb5q-G4R8I', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 11:25:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (65, 'INV-20260925-0007', 'TnWuODIx4OIUBObjRiiIV4bylkeLXhMv', 2, 1, NULL, 25, 0, 0.00, 11, 36, 2, '2026-09-25 11:56:00', 1140.00, 0.00, 0.00, 1140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (66, 'INV-20260925-0008', 'Oi_DVUeqc9M4ejazL6z_f-XJfpLm2YkB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 12:38:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (67, 'INV-20260925-0009', 'jw5gqDbvEObHnYzMFzDUYHVlPB1I0lkx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 12:49:00', 215.00, 0.00, 0.00, 215.00, 'online', 'completed');
INSERT INTO public.sales VALUES (68, 'INV-20260925-0010', '9FpKn3Ar2it2zU6VRTK0NUxwr3-bAGQi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-25 13:39:00', 112.00, 0.00, 0.00, 112.00, 'card', 'completed');
INSERT INTO public.sales VALUES (69, 'INV-20260925-0011', '0gfCTas8wiXhHaxFK7LLDK4VLljsSORp', 2, 1, NULL, 36, 0, 0.00, 0, 36, 2, '2026-09-25 15:47:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (70, 'INV-20260926-0001', 'XyglhJDR7dUFVgbbhrfzMC8jcs4tD3Wn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 04:12:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (71, 'INV-20260926-0002', 's9ZLXasJNeNY-mHsa-ZA_NeTGw1tCb1Y', 2, 1, NULL, 36, 0, 0.00, 9, 45, 2, '2026-09-26 05:15:00', 919.00, 0.00, 0.00, 919.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (72, 'INV-20260926-0003', 'XDm95Z7_9s-Ege11m71HQ5JMcgE8b3Xq', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 05:27:00', 214.00, 0.00, 0.00, 214.00, 'online', 'completed');
INSERT INTO public.sales VALUES (73, 'INV-20260926-0004', '4HDvZLC2zhZE3F7WmH8Rnor0TQyIyUL8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 06:40:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (74, 'INV-20260926-0005', 'EvgJ5jUyqzr67_kvnIRd2qW9KilHDM5q', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 07:57:00', 32.00, 0.00, 0.00, 32.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (75, 'INV-20260926-0006', 'Y1B4aEFUtu4I7PzEBZUmr-wHKaRukDlO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 08:18:00', 260.00, 0.00, 0.00, 260.00, 'online', 'completed');
INSERT INTO public.sales VALUES (76, 'INV-20260926-0007', 'N2ru8njG-IIQGE9QNEIRFX6_8-p0y4_t', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 09:12:00', 1020.00, 0.00, 0.00, 1020.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (77, 'INV-20260926-0008', 'qWpgM8-B3IMsFkj0H5yRFdDGS1Y4pUOF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 12:55:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (78, 'INV-20260926-0009', 'IM18sx2GxJej4OwPSOCqZNLrDCrb9RMj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-26 13:26:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (79, 'INV-20260926-0010', 'E9rd2oq4Bmh9f3BSoFIOy8AEfrbdJsTR', 2, 1, NULL, 45, 0, 0.00, 0, 45, 2, '2026-09-26 14:40:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (80, 'INV-20260927-0001', 'baaX-gpVJL1EHZc9fCNPQ1OyN3EoEFEF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 04:52:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (81, 'INV-20260927-0002', 'szYE5GnSmxjucoIqaw9yveKApzpdFUUp', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 04:55:00', 557.00, 0.00, 0.00, 557.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (82, 'INV-20260927-0003', 'pUlpvZfQdoOi7g4jNeNreUXeVqCrO1JL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 08:44:00', 3790.00, 0.00, 0.00, 3790.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (83, 'INV-20260927-0004', '194ujkmOe0oIHUoLwv0Kf_TKAzW-Qpgl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 09:37:00', 84.00, 0.00, 0.00, 84.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (84, 'INV-20260927-0005', 'yY_fw9cRUAt87QKYl3gjT4u-Vre7oFHb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 11:45:00', 45.00, 0.00, 0.00, 45.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (85, 'INV-20260927-0006', '-usgp63qDiHmpeACRW7_urt2SyLuwiw7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 12:01:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (86, 'INV-20260927-0007', 'lbLjbtUz9pECGvA-sAVveHfCArpvBd6Y', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-27 12:46:00', 386.00, 0.00, 0.00, 386.00, 'card', 'completed');
INSERT INTO public.sales VALUES (87, 'INV-20260927-0008', 'sKf597ScWBIiNMonbUYYdZNbhhTH4nue', 3, 1, NULL, 50, 0, 0.00, 6, 56, 2, '2026-09-27 13:50:00', 635.00, 0.00, 0.00, 635.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (88, 'INV-20260927-0009', 'A-t4zLUxAPOt-5tS9yhUFMYTNcwC7Na0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 15:30:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (89, 'INV-20260928-0001', 'botS24K5GuJJ2ZGdQtrBFksqCJ1akIgK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-28 04:37:00', 612.00, 0.00, 0.00, 612.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (90, 'INV-20260928-0002', 'R6xO7TsYUDkFPI82RBjHLcaJjldT1Q7I', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-28 05:42:00', 720.00, 36.00, 0.00, 684.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (91, 'INV-20260928-0003', 'VqNnO8LpSLA8-lwkjoOsKK9qzIlVTz7L', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-28 06:32:00', 419.00, 0.00, 0.00, 419.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (92, 'INV-20260928-0004', 'kSSZNSsHIOYfsWP1k7ZnUSpkNd2fUI_m', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-28 07:59:00', 828.00, 41.40, 0.00, 786.60, 'card', 'completed');
INSERT INTO public.sales VALUES (93, 'INV-20260928-0005', 'n08FwqR9ffy6VeoPKBDeQFMaBHxXzlAn', 3, 1, NULL, 56, 0, 0.00, 0, 56, 2, '2026-09-28 08:49:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (94, 'INV-20260928-0006', 'GwWGVOk7lVTwkS9s3udmbla3Tx859CAZ', 3, 1, NULL, 56, 0, 0.00, 10, 66, 2, '2026-09-28 10:35:00', 1070.00, 0.00, 0.00, 1070.00, 'online', 'completed');
INSERT INTO public.sales VALUES (95, 'INV-20260928-0007', 'XRaGu0ISWnUitzox0SN9a4bVkBZt7I0K', 3, 1, NULL, 66, 0, 0.00, 41, 107, 2, '2026-09-28 11:46:00', 4113.00, 0.00, 0.00, 4113.00, 'online', 'completed');
INSERT INTO public.sales VALUES (96, 'INV-20260929-0001', 'gFJ_H7M102CqZKtv6iSnZCa5j_RN4rFX', 2, 1, NULL, 45, 0, 0.00, 4, 49, 1, '2026-09-29 04:22:00', 468.00, 0.00, 0.00, 468.00, 'online', 'completed');
INSERT INTO public.sales VALUES (97, 'INV-20260929-0002', 'WYQjBUSvNERGrPHI2VUiCEnjR5LFCDd1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-29 05:15:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (98, 'INV-20260929-0003', 'chyV0Gzi4KFa2d69F4Y_O6n5629XonaJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-29 05:49:00', 669.00, 0.00, 0.00, 669.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (99, 'INV-20260929-0004', '7ZrDga5-qw5Zd8X3YnCjhCt_a-4MpRur', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-29 06:54:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (100, 'INV-20260929-0005', 'vCjhkFUyuABPd2_5kz-f-7mIcmyU6Hxv', 3, 1, NULL, 107, 0, 0.00, 3, 110, 2, '2026-09-29 08:21:00', 398.00, 0.00, 0.00, 398.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (101, 'INV-20260929-0006', '4FXnUw9D6gKezc1M5T0aUfIsFXFjX0ou', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-29 10:07:00', 575.00, 0.00, 0.00, 575.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (102, 'INV-20260929-0007', 'qqmhWO-619-HQZKswCIrwzJemrhLoYBd', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-29 12:29:00', 165.00, 0.00, 0.00, 165.00, 'online', 'completed');
INSERT INTO public.sales VALUES (103, 'INV-20260929-0008', 'KxMVOYHL4hpV8mnW72D6KNIEuRXrl3q-', 3, 1, NULL, 110, 0, 0.00, 9, 119, 2, '2026-09-29 15:46:00', 977.00, 0.00, 0.00, 977.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (104, 'INV-20260930-0001', 'QaFVBSQO8aJUlsIJg5c94I_xE5yJ1hLD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 05:50:00', 310.00, 15.50, 0.00, 294.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (105, 'INV-20260930-0002', '4hLa9oySkDxSyd0y0bPAB0S5zX7o7KxO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 05:58:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (106, 'INV-20260930-0003', '0x0C42Cz2c3KFJC3D85MthrMTCXZmnvf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 06:24:00', 430.00, 0.00, 0.00, 430.00, 'card', 'completed');
INSERT INTO public.sales VALUES (107, 'INV-20260930-0004', '4RS6B-6aTfZWUNTe1VWPNe9qmH7CRC-d', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 09:02:00', 920.00, 0.00, 0.00, 920.00, 'card', 'completed');
INSERT INTO public.sales VALUES (108, 'INV-20260930-0005', 'UNZEgB4-vM02Kn-v1BYPSpAbnI4Anunq', 2, 1, NULL, 49, 0, 0.00, 1, 50, 2, '2026-09-30 11:45:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (109, 'INV-20260930-0006', '5sUWPe2-8WucsZms3dJKpYM-qzbcnN3b', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 13:03:00', 750.00, 0.00, 0.00, 750.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (110, 'INV-20260930-0007', 'DM8OT0iBUuN34mcMe7g5eGGIYMu2LjuK', 3, 1, NULL, 119, 0, 0.00, 7, 126, 2, '2026-09-30 13:30:00', 765.00, 0.00, 0.00, 765.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (111, 'INV-20260930-0008', 'X0lVrewPO5tVdxwySCmuaKUez6lraKD_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-09-30 14:24:00', 175.00, 0.00, 0.00, 175.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (112, 'INV-20260930-0009', 'fZIYBNS-_vdmifLVN8i9AFHWNxj6SwGb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-30 15:04:00', 588.00, 29.40, 0.00, 558.60, 'cash', 'completed');
INSERT INTO public.sales VALUES (113, 'INV-20261001-0001', 'TVFb1Ej6IPEgBX1jy6uBbLmVz2w2vpjb', 3, 1, NULL, 126, 0, 0.00, 6, 132, 1, '2026-10-01 06:58:00', 635.00, 31.75, 0.00, 603.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (114, 'INV-20261001-0002', 'SE-b4Nqc_vk6Qiojv25jgvMjn-pIteb4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 09:29:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (115, 'INV-20261001-0003', 'NoRZKXZpUVoPD6RgR47jZfqU4IPYh_2O', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 10:30:00', 3439.00, 0.00, 0.00, 3439.00, 'online', 'completed');
INSERT INTO public.sales VALUES (116, 'INV-20261001-0004', 'tp92gh3jNDVCfGjLQHUokIfr9kKrm14A', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 11:16:00', 1265.00, 0.00, 0.00, 1265.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (117, 'INV-20261001-0005', 'oK4qfVaKuiAhs5IFuiOKI1L1Ykhbkmd1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 11:42:00', 240.00, 12.00, 0.00, 228.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (118, 'INV-20261001-0006', 'T5pLbIwDpv0wALGEn1ABk1TkRD6ztVei', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 11:49:00', 472.00, 0.00, 0.00, 472.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (119, 'INV-20261001-0007', 'gSFztrZtho0GT1_GjBtNRZ9QGunKE7Rm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 12:58:00', 408.00, 0.00, 0.00, 408.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (120, 'INV-20261001-0008', 'KbceNgyqoiHdBAP_67dpe_eYUPPTLQ6f', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 13:27:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (121, 'INV-20261001-0009', '_k-GP6F9Pq_x_z2yyYhOqlMsPocOsTu4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-01 14:02:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (122, 'INV-20261001-0010', 'sUaprf6NMxh47TRqd2MMfA31sInTgpDs', 3, 1, NULL, 132, 0, 0.00, 3, 135, 2, '2026-10-01 14:10:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (123, 'INV-20261002-0001', '6K1rNpwkj-WEwOIO_Y7xUacm7mMH_02s', 3, 1, NULL, 135, 0, 0.00, 0, 135, 2, '2026-10-02 04:53:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (124, 'INV-20261002-0002', 'KtUS3TgVv4LhX6Bwf2PdTYOK9KL0BEbl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 05:33:00', 390.00, 0.00, 0.00, 390.00, 'card', 'completed');
INSERT INTO public.sales VALUES (125, 'INV-20261002-0003', '3UxeAYCduE2ZEjKKh-cwhB6yw5fdPF9A', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 05:57:00', 405.00, 0.00, 0.00, 405.00, 'card', 'completed');
INSERT INTO public.sales VALUES (126, 'INV-20261002-0004', 'ozMxDffib7cfOYwNLSkG90c_6wVOzs0G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 08:54:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (127, 'INV-20261002-0005', 'pqpztoX2W-pWddtc-n8JfPSQ8IqCjQ8B', 3, 1, NULL, 135, 0, 0.00, 7, 142, 2, '2026-10-02 10:02:00', 747.00, 0.00, 0.00, 747.00, 'card', 'completed');
INSERT INTO public.sales VALUES (128, 'INV-20261002-0006', 'CtuiuQMUQ8bUTrrnVniAKoeL4fvOr9y4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 10:18:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (129, 'INV-20261002-0007', '7tALS7ErmmIpTiEecyzQRiJehjBq4yBG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 11:33:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (130, 'INV-20261002-0008', 'yLmVVOdS8NLyLHzvS9U-4SWejSbo3PYL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 13:39:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (131, 'INV-20261002-0009', 'sd_HMlGQsOO02Dm5MZR-0VVTjlpJCxv3', 3, 1, NULL, 142, 0, 0.00, 0, 142, 1, '2026-10-02 14:23:00', 63.00, 0.00, 0.00, 63.00, 'online', 'completed');
INSERT INTO public.sales VALUES (132, 'INV-20261002-0010', 'sAdUeL8tcJ80q00Sbr3o_SeIevh_Eoj7', 3, 1, NULL, 142, 0, 0.00, 0, 142, 2, '2026-10-02 15:12:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (133, 'INV-20261002-0011', 'o_SBhsS9AxrFb-k7agJil1_vl5sfviFi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-02 15:59:00', 455.00, 0.00, 0.00, 455.00, 'card', 'completed');
INSERT INTO public.sales VALUES (134, 'INV-20261003-0001', 'DeT3UxCkRqcUBHvX9pAg7zTzR3P3aNBy', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 05:57:00', 191.00, 0.00, 0.00, 191.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (135, 'INV-20261003-0002', '8m2TUDxthMBOAEjP6oYKSqmjHzhPFKPl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 06:29:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (136, 'INV-20261003-0003', '-QNSJSeXNdT4qAPQLRD3FT2oOaz4tffQ', 2, 1, NULL, 50, 0, 0.00, 3, 53, 2, '2026-10-03 07:01:00', 390.00, 0.00, 0.00, 390.00, 'online', 'completed');
INSERT INTO public.sales VALUES (137, 'INV-20261003-0004', 'ZjaHnRxq17-ooG1dCgjr7ihbarxY79p6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 07:46:00', 1200.00, 0.00, 0.00, 1200.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (138, 'INV-20261003-0005', 'z6F-ZycY3zXYv_vFppSns3YBkgHkoqcR', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 09:20:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (139, 'INV-20261003-0006', '5Tx6aUuqFWdF23J3pzpKVKvyzXZKGj3Y', 3, 1, NULL, 142, 0, 0.00, 2, 144, 2, '2026-10-03 09:57:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (140, 'INV-20261003-0007', 'MiJuOwFzEBzu0oKXOJuZcpVPGgxhClOw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 14:03:00', 181.00, 0.00, 0.00, 181.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (141, 'INV-20261003-0008', '2Na5LFLYKBC1rPXTk7gUWEW0cfmaCYSJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 15:37:00', 130.00, 0.00, 0.00, 130.00, 'online', 'completed');
INSERT INTO public.sales VALUES (142, 'INV-20261003-0009', 'GBJ1MqZnBiopEjwadKoAlJVB4ebjzAgb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-03 15:46:00', 774.00, 0.00, 0.00, 774.00, 'online', 'completed');
INSERT INTO public.sales VALUES (143, 'INV-20261004-0001', 'tAuqaNJI2OmW0AdOuiU2C8rkZU87IQZj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-04 05:07:00', 3660.00, 0.00, 0.00, 3660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (144, 'INV-20261004-0002', 'jyNfwejpXMeGOEDRvDA-xyH3EtzkJVnX', 3, 1, NULL, 144, 0, 0.00, 2, 146, 2, '2026-10-04 06:10:00', 294.00, 0.00, 0.00, 294.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (145, 'INV-20261004-0003', 'a7ZYOJmqL2fsAV1MJATfPc3m3fGgTPA-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-04 06:12:00', 1055.00, 0.00, 0.00, 1055.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (146, 'INV-20261004-0004', 'vQL0X3HbtG9l5CVS57NxjFAFTs-VOJrD', 3, 1, NULL, 146, 0, 0.00, 1, 147, 2, '2026-10-04 06:38:00', 195.00, 0.00, 0.00, 195.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (147, 'INV-20261004-0005', 'Kkgpv53DNj9cche0ExYpOWj4qHPSCZi2', 3, 1, NULL, 147, 0, 0.00, 0, 147, 2, '2026-10-04 07:39:00', 84.00, 0.00, 0.00, 84.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (148, 'INV-20261004-0006', '6A9BLTpXq1Lp82tOjRpzwnzUVAC2J2r4', 3, 1, NULL, 147, 0, 0.00, 2, 149, 2, '2026-10-04 08:49:00', 241.00, 0.00, 0.00, 241.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (149, 'INV-20261004-0007', 'zhtXimRGLPvDful5cXr9xGvhoQqsltoa', 2, 1, NULL, 53, 0, 0.00, 1, 54, 2, '2026-10-04 09:41:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (150, 'INV-20261004-0008', 'IBXabQoOThKJZI-vNaOcEIRT94Bl1Z8H', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-04 09:51:00', 130.00, 0.00, 0.00, 130.00, 'online', 'completed');
INSERT INTO public.sales VALUES (151, 'INV-20261004-0009', 'xIsqA7x8ocdGvERrFKs5vNboG0hPA4lG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-04 11:28:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (152, 'INV-20261004-0010', 'bLmF9thavUdQkB-v-7blB5j1H-w9EwIk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-04 15:01:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (153, 'INV-20261005-0001', 'xrmcKjyLJdGVlYYXhdpDnUqkOjfZVjV_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 05:25:00', 555.00, 0.00, 0.00, 555.00, 'card', 'completed');
INSERT INTO public.sales VALUES (154, 'INV-20261005-0002', 'ykLhBAfl87ay9KncJ_GMD_VfonliWyL_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 05:33:00', 875.00, 0.00, 0.00, 875.00, 'online', 'completed');
INSERT INTO public.sales VALUES (155, 'INV-20261005-0003', 'fn4LCGRNmSbhy_DjB1kgDvwho9EKXTRs', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 06:29:00', 780.00, 0.00, 0.00, 780.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (156, 'INV-20261005-0004', '-oQMtNwy3_GH8fUjBIdP9AVsb681CSKl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 08:48:00', 808.00, 0.00, 0.00, 808.00, 'card', 'completed');
INSERT INTO public.sales VALUES (157, 'INV-20261005-0005', 'Eg_AUF7dACH6Dzvy9z8gC3K7GKuMCotm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 10:23:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (158, 'INV-20261005-0006', 'czbOxwvivbfN4W_MUmtVlN44e2xmQpUm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 11:04:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (159, 'INV-20261005-0007', 'mv_NEnQ-fD64LzblOjJJbqC3CYMyFSqo', 2, 1, NULL, 54, 0, 0.00, 0, 54, 2, '2026-10-05 13:27:00', 87.00, 0.00, 0.00, 87.00, 'online', 'completed');
INSERT INTO public.sales VALUES (160, 'INV-20261005-0008', 'keQ-ISmXQD-GIW2wY6y_JdVMkTsSMcTu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-05 14:19:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (161, 'INV-20261006-0001', 'lgJ8uJCyxMDeWb7SGmItfJLiw2g6zOB4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-06 04:16:00', 555.00, 0.00, 0.00, 555.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (162, 'INV-20261006-0002', 'MSL9qQcFBAyfVtUqyLavyaRxAkAelcSj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-06 04:37:00', 1143.00, 0.00, 0.00, 1143.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (163, 'INV-20261006-0003', 'bPaNPGqjwwMND9W5zTaZBgTX0UfhOkrR', 3, 1, NULL, 149, 0, 0.00, 2, 151, 2, '2026-10-06 08:52:00', 215.00, 10.75, 0.00, 204.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (164, 'INV-20261006-0004', 'CLeeCZFZg1kafO8UAFMhl533k4yDFrpo', 3, 1, NULL, 151, 0, 0.00, 2, 153, 2, '2026-10-06 09:17:00', 288.00, 0.00, 0.00, 288.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (165, 'INV-20261006-0005', 'cb7Qnpd4Qlehg--evjGl210GdXtR7rif', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-06 10:39:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (166, 'INV-20261006-0006', 'v5QZOH8zUyumfbi-0szXSAQTHtTgsCXi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-06 13:55:00', 540.00, 0.00, 0.00, 540.00, 'card', 'completed');
INSERT INTO public.sales VALUES (167, 'INV-20261006-0007', '82_R6OjL5nYL099iFJukboj1H71boUea', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-06 14:46:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (168, 'INV-20261006-0008', 'QGYCXBbYbFu8fAxuw3HKrlSou-_dTp3V', 3, 1, NULL, 153, 0, 0.00, 3, 156, 2, '2026-10-06 14:58:00', 352.00, 0.00, 0.00, 352.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (169, 'INV-20261006-0009', 'XWIncZZA86Qc8CdtLJ3RLSsu5f9xEg9s', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 15:20:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (170, 'INV-20261007-0001', 'wfWM9gJ7AWUr2eDAixbdlsRMfR2SbrZS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-07 07:39:00', 970.00, 0.00, 0.00, 970.00, 'online', 'completed');
INSERT INTO public.sales VALUES (171, 'INV-20261007-0002', '_ZaDU5bdZEOWT8CdE49D-WgOAOUJAxq9', 3, 1, NULL, 156, 0, 0.00, 5, 161, 1, '2026-10-07 08:41:00', 582.00, 0.00, 0.00, 582.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (172, 'INV-20261007-0003', 'aM18uwisJTENfci9vLduHKjuO-eJ6XlX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-07 10:10:00', 650.00, 32.50, 0.00, 617.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (173, 'INV-20261007-0004', 'WY5r73BuMY4JuoMuqTr651WU6qf-iV_N', 2, 1, NULL, 54, 0, 0.00, 11, 65, 2, '2026-10-07 10:12:00', 1105.00, 0.00, 0.00, 1105.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (174, 'INV-20261007-0005', 'FQTpzxqMQ0U2hA_eFCBjENK-77PJEs7w', 3, 1, NULL, 161, 0, 0.00, 7, 168, 2, '2026-10-07 10:19:00', 700.00, 0.00, 0.00, 700.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (175, 'INV-20261007-0006', '7TdzGNS8YcT3WtzU5U8oIN3Kf9BHNWMf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-07 10:47:00', 380.00, 0.00, 0.00, 380.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (176, 'INV-20261007-0007', '1yBiNSR7863g1sQZAF4RVdgGSrYCtzHN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-07 12:31:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (177, 'INV-20261007-0008', '4h1ZgKHM5B6TQvxakT3_M_BhUSvtU_4n', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 14:22:00', 360.00, 18.00, 0.00, 342.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (178, 'INV-20261008-0001', 'bGHV7aTkvMCz5qvGQQsvfblk7VDggxpx', 2, 1, NULL, 65, 0, 0.00, 8, 73, 2, '2026-10-08 04:29:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (179, 'INV-20261008-0002', 'c7F2C5HhIM-z1WCzEtORGw3lShMn9JkW', 2, 1, NULL, 73, 0, 0.00, 0, 73, 2, '2026-10-08 05:07:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (180, 'INV-20261008-0003', 'PM8y_JLCU7Cibx7GMKuyHq8tCoOc5E1j', 2, 1, NULL, 73, 0, 0.00, 3, 76, 2, '2026-10-08 05:20:00', 327.00, 0.00, 0.00, 327.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (181, 'INV-20261008-0004', 'ycArrNpOXnnIhkI1XDb43kTaQqG1QIQZ', 3, 1, NULL, 168, 0, 0.00, 2, 170, 2, '2026-10-08 06:11:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (182, 'INV-20261008-0005', 'yRpA-IGOMJQMdfkZuq7Urh_XotKXUhRo', 2, 1, NULL, 76, 0, 0.00, 0, 76, 2, '2026-10-08 06:55:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (183, 'INV-20261008-0006', 'QAItYUf-GpWYWp2tLvfLTn3AU480bsF0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-08 09:11:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (184, 'INV-20261008-0007', 'nCHe3vohRY7xXy8BN9vwKRekG67OViH2', 3, 1, NULL, 170, 0, 0.00, 2, 172, 2, '2026-10-08 11:23:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (185, 'INV-20261008-0008', 'TN4Qee5pykE044Er1z1cl29YeNVYy_1q', 2, 1, NULL, 76, 0, 0.00, 2, 78, 2, '2026-10-08 13:45:00', 240.00, 12.00, 0.00, 228.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (186, 'INV-20261008-0009', 'kGl7rgx-60mmaI5LCPo1CwsgkI4cG4aZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-08 13:48:00', 1290.00, 0.00, 0.00, 1290.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (187, 'INV-20261008-0010', 'mxbCjcRfS3bjFtDRIBDUbvjmEXAxmYJG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-08 14:29:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (188, 'INV-20261008-0011', 'Fm9oIQYNIuR3YINDgIjQ8tJ71sIiP3bF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-08 14:57:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (189, 'INV-20261009-0001', '-DH9xfmKeYdDytcdrBb_JmxDsv12uelG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-09 04:46:00', 438.00, 0.00, 0.00, 438.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (190, 'INV-20261009-0002', 'LO48Cu6GZKVD1lCNiaa_vWUqYpWsL1FE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-09 05:15:00', 228.00, 0.00, 0.00, 228.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (191, 'INV-20261009-0003', 'kALX_f2xnFrgM0TWP0ok_N7OsJO17Mvi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-09 05:50:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (192, 'INV-20261009-0004', '7DHmwJw4EhfiV-VqT8mvTnCWjBi7YLkG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-09 06:11:00', 39.00, 0.00, 0.00, 39.00, 'online', 'completed');
INSERT INTO public.sales VALUES (193, 'INV-20261009-0005', 'YmYfdgkhe0TdJtYZvw9LK0rla2tGi7ft', 3, 1, NULL, 172, 0, 0.00, 2, 174, 2, '2026-10-09 06:20:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (194, 'INV-20261009-0006', 'NzDBJochNVWwA4on6FeH-wldiHZP5k4G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 06:27:00', 970.00, 0.00, 0.00, 970.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (195, 'INV-20261009-0007', 'pUrsVApTTLsYkfSE242Zr4qZZcWHzWs7', 3, 1, NULL, 174, 0, 0.00, 2, 176, 2, '2026-10-09 08:48:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (196, 'INV-20261009-0008', '6RnIh-Nj3fAxNN3HNzTCQfo1vzjx_axY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-09 12:37:00', 1115.00, 0.00, 0.00, 1115.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (197, 'INV-20261009-0009', 'aRCr1dgOX__gL30viaeShDOxFVbQJ5y0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 12:47:00', 447.00, 0.00, 0.00, 447.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (198, 'INV-20261010-0001', 'YPHJb2igh5-Gulu2xiclrtR8ZEpwMwLU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-10 05:03:00', 392.00, 0.00, 0.00, 392.00, 'card', 'completed');
INSERT INTO public.sales VALUES (199, 'INV-20261010-0002', 'hFDjlV5C2_2LOJZgE1LXASdUxvDpG1tE', 2, 1, NULL, 78, 0, 0.00, 7, 85, 2, '2026-10-10 06:54:00', 765.00, 0.00, 0.00, 765.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (200, 'INV-20261010-0003', 'EWaf5Hm0u04NhZHmoFJqnvwAHH-O4BjH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-10 11:31:00', 84.00, 0.00, 0.00, 84.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (201, 'INV-20261010-0004', '4naG7cFKq2dhcI_hElgcTJp6X9he0jox', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-10 12:58:00', 525.00, 0.00, 0.00, 525.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (202, 'INV-20261010-0005', 'U-Hvg24CJWrGF4vWUAvvCY-uNAJASt1k', 2, 1, NULL, 85, 0, 0.00, 10, 95, 2, '2026-10-10 15:32:00', 1010.00, 0.00, 0.00, 1010.00, 'card', 'completed');
INSERT INTO public.sales VALUES (203, 'INV-20261010-0006', 'QGpeiigBC3sFkcyNkLtV4haQ-2CxiKiZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-10 15:37:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (204, 'INV-20261011-0001', 'fzMJIiHXQ2yRUgoURSTEEPIAc_ixBIi9', 2, 1, NULL, 95, 0, 0.00, 4, 99, 2, '2026-10-11 06:20:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (205, 'INV-20261011-0002', 'zMWoeyUMKnvpzHJ_yv97GshHSgsKnrwi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-11 07:39:00', 478.00, 0.00, 0.00, 478.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (206, 'INV-20261011-0003', 'CltciT9AR-_On2h0jNIUF7Cg6K1SGmgv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 09:28:00', 295.00, 0.00, 0.00, 295.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (207, 'INV-20261011-0004', 'VltOGc_eS_IqpCvfVEbMQGmwwreVNH0s', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-11 10:56:00', 54.00, 0.00, 0.00, 54.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (208, 'INV-20261011-0005', 'nv0_DG-kjK-CURwIHzOQOi9W8rSDSVpc', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 11:07:00', 84.00, 0.00, 0.00, 84.00, 'card', 'completed');
INSERT INTO public.sales VALUES (209, 'INV-20261011-0006', 'XDJwT94cOWiKuzIuJvroPxy7gqA1sc2k', 3, 1, NULL, 176, 0, 0.00, 1, 177, 2, '2026-10-11 13:07:00', 195.00, 0.00, 0.00, 195.00, 'card', 'completed');
INSERT INTO public.sales VALUES (210, 'INV-20261011-0007', 'jqqiL0yBa0GQ4dEvIknkqUdr5SzuhEXv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-11 14:53:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (211, 'INV-20261011-0008', 'oWQMBRt2HTjk5wC_zflrSk6NtmlPnb53', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-11 15:37:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (212, 'INV-20261012-0001', 'QeXrlH9vdZicb9ywEq6EZ_KaolrfZ8XU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 06:43:00', 595.00, 0.00, 0.00, 595.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (213, 'INV-20261012-0002', 'DcYLzQRJAdN6MMibLowU5jU1_Hp0sJJ0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 08:33:00', 890.00, 0.00, 0.00, 890.00, 'online', 'completed');
INSERT INTO public.sales VALUES (214, 'INV-20261012-0003', '1rY_JQrEeIGksQ-w6n0803mX3gj_cJ8f', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 12:08:00', 39.00, 1.95, 0.00, 37.05, 'cash', 'completed');
INSERT INTO public.sales VALUES (215, 'INV-20261012-0004', '-XVpnOkWF4QBFCR0AyqsytaWmlbVr_io', 2, 1, NULL, 99, 0, 0.00, 2, 101, 2, '2026-10-12 12:09:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (216, 'INV-20261012-0005', 'ZbIxA1Ag0E_82Rw4DKh-Qo0c9K4lEHlJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 12:47:00', 803.00, 0.00, 0.00, 803.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (217, 'INV-20261012-0006', 'a50mnlb3fSyKFGx89wCMbqOcTkNZrtTv', 3, 1, NULL, 177, 0, 0.00, 5, 182, 2, '2026-10-12 13:10:00', 515.00, 0.00, 0.00, 515.00, 'card', 'completed');
INSERT INTO public.sales VALUES (218, 'INV-20261012-0007', '7INH0D_leM4V9WxNLqv-owVhpBapdMh3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 15:09:00', 423.00, 0.00, 0.00, 423.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (219, 'INV-20261012-0008', 'YFhtYOZs681gz9ZauxcxY2Eo_0LEqq_O', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-12 15:46:00', 352.00, 0.00, 0.00, 352.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (220, 'INV-20261013-0001', 'av1w6-AhiEYEvBn4q7DrxuBCZs1xmCff', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-13 05:10:00', 165.00, 8.25, 0.00, 156.75, 'online', 'completed');
INSERT INTO public.sales VALUES (221, 'INV-20261013-0002', 'LFny4Ah9qoX1oHaUW3RLitL4iqoumV49', 2, 1, NULL, 101, 0, 0.00, 6, 107, 1, '2026-10-13 07:13:00', 630.00, 0.00, 0.00, 630.00, 'online', 'completed');
INSERT INTO public.sales VALUES (222, 'INV-20261013-0003', 'DFh4iylT6I_h20rnjtsG3sQ9SJEIsbbA', 3, 1, NULL, 182, 0, 0.00, 2, 184, 2, '2026-10-13 07:48:00', 215.00, 10.75, 0.00, 204.25, 'card', 'completed');
INSERT INTO public.sales VALUES (223, 'INV-20261013-0004', '4uSEtL70lWFkvhLow6zz4q3tKjQDBEel', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-13 10:51:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (224, 'INV-20261013-0005', '78LpDSxu5zmGi_V-v5IqIJ2UWquU3NDd', 2, 1, NULL, 107, 0, 0.00, 6, 113, 2, '2026-10-13 11:37:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (225, 'INV-20261013-0006', 'tepB8Ci00P0nApqzKVeFjkWJExr5gf61', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-13 11:39:00', 1620.00, 0.00, 0.00, 1620.00, 'card', 'completed');
INSERT INTO public.sales VALUES (226, 'INV-20261013-0007', '7tpnCtXWlGCRoexoeolQELYHTn56vmhf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-13 13:04:00', 326.00, 0.00, 0.00, 326.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (227, 'INV-20261013-0008', 'ArX4f-97NiBE-TlKB-h0kMQHeHougrqe', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-13 13:52:00', 3400.00, 0.00, 0.00, 3400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (228, 'INV-20261013-0009', 'IotJPlCy4Dro1rlqX0J6w9uTljjzUOeY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-13 14:29:00', 411.00, 0.00, 0.00, 411.00, 'card', 'completed');
INSERT INTO public.sales VALUES (229, 'INV-20261013-0010', 'cn72X6tIhSFgusL4_jCq0P2rMZ60IAkz', 2, 1, NULL, 113, 0, 0.00, 3, 116, 2, '2026-10-13 14:56:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (230, 'INV-20261013-0011', 'cGYs_9HrEXdBC7Q5iXj1bTp-075gNRoA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-13 15:09:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (231, 'INV-20261014-0001', 'w9cpG_Xg_KJ1dMy3EHOZ2dbBCnsW57gF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 06:27:00', 459.00, 0.00, 0.00, 459.00, 'card', 'completed');
INSERT INTO public.sales VALUES (232, 'INV-20261014-0002', '2Eskd_MyL2VW6IMcqOsaStlq-kptZtaU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 07:14:00', 390.00, 0.00, 0.00, 390.00, 'online', 'completed');
INSERT INTO public.sales VALUES (233, 'INV-20261014-0003', '7VjrIJ3VrQ1pSVmtFKLTNk37iJaPiLHA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 08:49:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (234, 'INV-20261014-0004', 'kgrCasauQ7CqsHJLRlqw8xASaQag4i2x', 2, 1, NULL, 116, 0, 0.00, 13, 129, 1, '2026-10-14 10:19:00', 1355.00, 0.00, 0.00, 1355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (235, 'INV-20261014-0005', '-TvvsZbjsIPj1kV0XHOSxK6POvIr-JC6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 10:25:00', 288.00, 0.00, 0.00, 288.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (236, 'INV-20261014-0006', 'cye9lkT4l6YE1w5dy2_3TSlv_TbZtQ6P', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 10:37:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (237, 'INV-20261014-0007', '8wwLJOTPHWMKdoNZ-E5mGfGUg1RlRJ1G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 12:10:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (238, 'INV-20261014-0008', 'w9qtXrKqi581JYFSFDuQMhwBiaahc4ms', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 15:29:00', 270.00, 0.00, 0.00, 270.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (239, 'INV-20261014-0009', 'k_JkDMjJFEZK1L7GgFr_ybfFB6D57A74', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-14 15:52:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (240, 'INV-20261015-0001', '2z40TC96VJ4QeMHZquPXq_ZGsIU8fVRx', 3, 1, NULL, 184, 0, 0.00, 0, 184, 1, '2026-10-15 04:06:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (241, 'INV-20261015-0002', 'GhLIixyCRMQonCg1OjvPyIReDyK04AxE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-15 04:09:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (242, 'INV-20261015-0003', 'M_KbsCwOOXdgYetV6FUcIjAWzucj8WLX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-15 06:23:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (243, 'INV-20261015-0004', '6vNuu6HcVvVcOfVAkviUAc5-GcDPDxSG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-15 07:03:00', 500.00, 0.00, 0.00, 500.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (244, 'INV-20261015-0005', 'ofTuFc93RUZis5kiv9gpgpqKf1r-9EuC', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-15 10:02:00', 635.00, 0.00, 0.00, 635.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (245, 'INV-20261015-0006', 'MYExQ6sk81FaBgZJ1J-LBUHsnwH4k3qo', 3, 1, NULL, 184, 0, 0.00, 0, 184, 2, '2026-10-15 12:56:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (246, 'INV-20261015-0007', 'jvEFKFS-9RB1IH143r2unldbuRGHrNr6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 13:02:00', 480.00, 0.00, 0.00, 480.00, 'card', 'completed');
INSERT INTO public.sales VALUES (247, 'INV-20261015-0008', 'GtA2ulam3WCtxW0PPMA_wjeoO-5B0An_', 2, 1, NULL, 129, 0, 0.00, 5, 134, 2, '2026-10-15 13:38:00', 550.00, 0.00, 0.00, 550.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (248, 'INV-20261015-0009', 'ob2QEMiYa8qx4tCEne_ibAiVr8CFfdOx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-15 15:15:00', 1160.00, 0.00, 0.00, 1160.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (249, 'INV-20261016-0001', 'b3A1VSHoGd_MEzVix0uE10-VQ7qXD4tq', 3, 1, NULL, 184, 0, 0.00, 1, 185, 2, '2026-10-16 04:30:00', 134.00, 0.00, 0.00, 134.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (250, 'INV-20261016-0002', '6cUdg7yDrzp6W61-C93XJcmn9hihBy1G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 05:27:00', 400.00, 0.00, 0.00, 400.00, 'card', 'completed');
INSERT INTO public.sales VALUES (251, 'INV-20261016-0003', 'OFa7LkBOCA696oEiiwQ5pzUgPE_vnc6A', 3, 1, NULL, 185, 0, 0.00, 2, 187, 2, '2026-10-16 07:32:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (252, 'INV-20261016-0004', 'RgjguNgyjPkqFTmpU2CB6olRBZvqU9Vy', 2, 1, NULL, 134, 0, 0.00, 3, 137, 2, '2026-10-16 08:34:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (253, 'INV-20261016-0005', 'Y6zOld2NZmHQcMXwiqsh4ZtMoVsedfk5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 09:06:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (254, 'INV-20261016-0006', 'h0_ediGHfblCvAcwTzSN0aG9bjGsy2YG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 09:24:00', 650.00, 32.50, 0.00, 617.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (255, 'INV-20261016-0007', 'dBiPqUF6Qh_KOnTBTQ1mWHTbqf6hUTa7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 09:48:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (256, 'INV-20261016-0008', 'eQ6gcaNgrK4aeiC5VLORBNER6JyM9aGl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 10:33:00', 660.00, 0.00, 0.00, 660.00, 'card', 'completed');
INSERT INTO public.sales VALUES (257, 'INV-20261016-0009', 'L8nSUbfP-AI-_J5fQW7UyvrwNwPER-qU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 12:32:00', 540.00, 0.00, 0.00, 540.00, 'card', 'completed');
INSERT INTO public.sales VALUES (258, 'INV-20261016-0010', '65PicUbXf9BU_x1KdfqA2fE_6VhE7mdo', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-16 13:26:00', 393.00, 0.00, 0.00, 393.00, 'online', 'completed');
INSERT INTO public.sales VALUES (259, 'INV-20261017-0001', 'sILZfC6PZOBxiZ-aAkt8pXdv9voRqjTk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-17 06:18:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (260, 'INV-20261017-0002', 'znP_utCWU5vsyqylJWqsVKq1-L8LBUN-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 07:34:00', 1128.00, 0.00, 0.00, 1128.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (261, 'INV-20261017-0003', 'Lx2oF5xEGebcXsevvo1OgkqyoW-XWUs0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-17 08:12:00', 219.00, 0.00, 0.00, 219.00, 'card', 'completed');
INSERT INTO public.sales VALUES (262, 'INV-20261017-0004', 'zB__mwuKDhb6AP7G7FXyPFUeGkmjEI26', 2, 1, NULL, 137, 0, 0.00, 1, 138, 2, '2026-10-17 09:07:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (263, 'INV-20261017-0005', 'RLUG8cEsvP1Z4COkSSi3NU9uI7tuWojh', 2, 1, NULL, 138, 0, 0.00, 11, 149, 2, '2026-10-17 09:26:00', 1170.00, 0.00, 0.00, 1170.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (264, 'INV-20261017-0006', 'OKSW6PHqjfb_TQWplbhLJz8yxA8ZfiF8', 3, 1, NULL, 187, 0, 0.00, 2, 189, 2, '2026-10-17 09:33:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (265, 'INV-20261017-0007', 'ebYW1816zga-LCzLMsljM6OiJdV8qBBI', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 11:25:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (266, 'INV-20261017-0008', 'qUKzR_G4z92tszA5_BU297rtfVWeHb_p', 3, 1, NULL, 189, 0, 0.00, 7, 196, 2, '2026-10-17 11:30:00', 745.00, 0.00, 0.00, 745.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (267, 'INV-20261017-0009', '6ZXcl7dFssNcIdAumoJTlyGieFhHV1B7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-17 14:06:00', 130.00, 0.00, 0.00, 130.00, 'online', 'completed');
INSERT INTO public.sales VALUES (268, 'INV-20261018-0001', 'y7e-Dwfskc1I999frxgY0SvFVwLgYBlj', 2, 1, NULL, 149, 0, 0.00, 2, 151, 2, '2026-10-18 05:58:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (269, 'INV-20261018-0002', '5bYoqKkQZPO5Ro1Me9vvNyWWDJeh-uCz', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-18 07:31:00', 298.00, 0.00, 0.00, 298.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (270, 'INV-20261018-0003', 'dK6BvLgSLS9apdDbKhmvdvTAyvQDvqZS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-18 09:26:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (271, 'INV-20261018-0004', 'RaszZ6_Rre2BHAio2i75-3wKwpbilJ5a', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-18 09:39:00', 294.00, 0.00, 0.00, 294.00, 'online', 'completed');
INSERT INTO public.sales VALUES (272, 'INV-20261018-0005', 'VUHkPR3FlI1PaYLHdL5wKV6Czsp30tqC', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-18 09:53:00', 840.00, 0.00, 0.00, 840.00, 'online', 'completed');
INSERT INTO public.sales VALUES (273, 'INV-20261018-0006', 'oWE9165AUC5g7-sV9ZpLwOSUTcw54aHn', 3, 1, NULL, 196, 0, 0.00, 6, 202, 2, '2026-10-18 10:23:00', 615.00, 0.00, 0.00, 615.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (274, 'INV-20261018-0007', 'BzQVx150uriCZ9WYYLHDk62JA7YvrLoB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-18 12:42:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (275, 'INV-20261019-0001', 'X2-WKAuDMBfHtggO9ajTNNDRuLXI3TnL', 3, 1, NULL, 202, 0, 0.00, 7, 209, 2, '2026-10-19 05:56:00', 740.00, 0.00, 0.00, 740.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (276, 'INV-20261019-0002', '5X4U9_15ylnTairrUh9VGnrfhxar2YOD', 2, 1, NULL, 151, 0, 0.00, 13, 164, 2, '2026-10-19 11:13:00', 1383.00, 0.00, 0.00, 1383.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (277, 'INV-20261019-0003', 'nyzVJmp2mJEREDbARsPnexaQMnvxvGdt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-19 13:28:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (278, 'INV-20261019-0004', 'G-V2BQkZGHSF7FDg5OMBu_QMjWvz0i4E', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-19 14:11:00', 242.00, 0.00, 0.00, 242.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (279, 'INV-20261019-0005', 'i9dHr8w2yj9haKeGQE0tyw-XiRPraOiM', 2, 1, NULL, 164, 0, 0.00, 6, 170, 2, '2026-10-19 14:32:00', 648.00, 0.00, 0.00, 648.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (280, 'INV-20261019-0006', 'nZIx9UOZH0KvMh5FP78xHe2QjFRxFEK5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-19 14:34:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (281, 'INV-20261019-0007', '_uc45fdq4ErGoUog6pzTjGQoZbl5Swh0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-19 15:28:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (282, 'INV-20261019-0008', 'xJojG2s_h_oBzEoCDODhMcnSCOGtUwqw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-19 15:50:00', 705.00, 0.00, 0.00, 705.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (283, 'INV-20261020-0001', 't7iojAuhlmCbaWT46sRwnOvXxIlF-MmI', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 05:00:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (284, 'INV-20261020-0002', 'QPcjVwODnKQ2h77eP1P1ukke9XAnlJei', 3, 1, NULL, 209, 0, 0.00, 0, 209, 1, '2026-10-20 06:18:00', 95.00, 0.00, 0.00, 95.00, 'online', 'completed');
INSERT INTO public.sales VALUES (285, 'INV-20261020-0003', 'ouiUO9N9K6JpOlMdP2tViaJsYK592__5', 2, 1, NULL, 170, 0, 0.00, 5, 175, 2, '2026-10-20 08:13:00', 588.00, 0.00, 0.00, 588.00, 'card', 'completed');
INSERT INTO public.sales VALUES (286, 'INV-20261020-0004', 'VVk6GZZimroaI0r_flxQsjK4ThetEhKC', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 09:04:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (287, 'INV-20261020-0005', 'i4_MIw3o_XqmO195xI4fnylQXW4St7pW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 10:52:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (288, 'INV-20261020-0006', 'fs0mfehocnasDp0pbzmIMBvU0yhQ5xYa', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 11:29:00', 112.00, 0.00, 0.00, 112.00, 'card', 'completed');
INSERT INTO public.sales VALUES (289, 'INV-20261020-0007', 'ZdQ1tAO-QkyRB1jVs0JMLT1ZpjM0-xsu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 12:19:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (290, 'INV-20261020-0008', '6b0I0bYv8ZF-L_MCy_n6eEipaYwGm_IW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 14:24:00', 605.00, 0.00, 0.00, 605.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (291, 'INV-20261020-0009', 'OghfcPQYBGStoI9D40BfnWNOCpO6WN2t', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 14:42:00', 399.00, 0.00, 0.00, 399.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (292, 'INV-20261020-0010', 'denFV8YSo4hpzm4Asr2F8371H4Ypi3Lr', 3, 1, NULL, 209, 0, 0.00, 8, 217, 2, '2026-10-20 15:11:00', 815.00, 0.00, 0.00, 815.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (293, 'INV-20261020-0011', 'ZvVlqEWTHzJF8__rhHYCqby5IfkTNStI', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-20 16:00:00', 543.00, 0.00, 0.00, 543.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (294, 'INV-20261021-0001', '1Sgyby9VUQaPXf8dse2r5TRTVDyFR4is', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 04:09:00', 1090.00, 0.00, 0.00, 1090.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (295, 'INV-20261021-0002', 'ZxkzbkGU_JYrKLsUqd-J9PBjEc1ICnSG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 05:45:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (296, 'INV-20261021-0003', 'PvqRdJIl70b2fxgBZ1wlyFcMh4Q4vnVj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 06:42:00', 480.00, 0.00, 0.00, 480.00, 'card', 'completed');
INSERT INTO public.sales VALUES (297, 'INV-20261021-0004', 'NqorXMjRmw7SVO9kyBoC-ctapS3GMgWA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 07:38:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (298, 'INV-20261021-0005', 'a6s1fCRDTffWTedp83n6S8Baue2FjUTM', 2, 1, NULL, 175, 0, 0.00, 1, 176, 2, '2026-10-21 10:20:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (299, 'INV-20261021-0006', 'NiJM-kLfFIbfntlPR-SnHzazIRFqFmV7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 14:56:00', 63.00, 0.00, 0.00, 63.00, 'online', 'completed');
INSERT INTO public.sales VALUES (300, 'INV-20261021-0007', 'xviZZJM0v26NvVfg120AH_7i9lc6INgD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-21 15:50:00', 902.00, 0.00, 0.00, 902.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (301, 'INV-20261021-0008', 'FLOi9QFrf15OYfXFkSAAsRlF7DU9_bRb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-21 15:56:00', 143.00, 0.00, 0.00, 143.00, 'card', 'completed');
INSERT INTO public.sales VALUES (302, 'INV-20261022-0001', 'GYJ34MSEJhr1WWBRwoMoNBXyYQR2TQ1l', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 04:17:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (303, 'INV-20261022-0002', 'lQZXPk8by-CmjSP4OOda1CynkUTw-3MV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-22 05:25:00', 3463.00, 0.00, 0.00, 3463.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (304, 'INV-20261022-0003', 'VrIV6dSrN67ZPexM1uGwQe19q1YiE1yt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-22 05:28:00', 112.00, 0.00, 0.00, 112.00, 'online', 'completed');
INSERT INTO public.sales VALUES (305, 'INV-20261022-0004', 'OmVgJ-RmDWtAFZ358HU2dW6MpHhI3ucL', 2, 1, NULL, 176, 0, 0.00, 9, 185, 2, '2026-10-22 05:55:00', 969.00, 0.00, 0.00, 969.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (306, 'INV-20261022-0005', 'PIHMsL4zuVWkGy1rBk8T5WPo_6kTUBga', 2, 1, NULL, 185, 0, 0.00, 0, 185, 2, '2026-10-22 09:17:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (307, 'INV-20261022-0006', 'VHDTqUbrJPAcalHKRyWm1TwepuRC6_dl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-22 10:09:00', 650.00, 0.00, 0.00, 650.00, 'online', 'completed');
INSERT INTO public.sales VALUES (308, 'INV-20261022-0007', 'DX05syRJ6G0bRa7qFMdjHw-WcdqyoMIH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-22 10:14:00', 485.00, 0.00, 0.00, 485.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (309, 'INV-20261022-0008', 'MkmNK8lYANZX_ACK7du_PmP2vdw93SOz', 2, 1, NULL, 185, 0, 0.00, 2, 187, 2, '2026-10-22 10:47:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (310, 'INV-20261022-0009', 'mv5fiKt2NgL3UEmAD-06LYu-c3NNb5zu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-22 13:09:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (311, 'INV-20261022-0010', 'Ia1RN3BXXrvygqMvAbgkszPIWuK9mSz1', 2, 1, NULL, 187, 0, 0.00, 14, 201, 2, '2026-10-22 15:58:00', 1435.00, 0.00, 0.00, 1435.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (312, 'INV-20261023-0001', 'VOQisM_WMG9PCq1ZntHX1yJLUpcWy_F_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 04:47:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (313, 'INV-20261023-0002', 'oxUcml5e88vtNAe6D1x-e90FIkgcH3fl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 06:02:00', 327.00, 0.00, 0.00, 327.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (314, 'INV-20261023-0003', '8UYtwe-lWTQ7uFAbnxD7HDVCAIJFqS5G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 06:41:00', 605.00, 0.00, 0.00, 605.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (315, 'INV-20261023-0004', 'bKprDhsTBE2JoWMYwhYsJr4KtS_PHecJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 07:53:00', 95.00, 4.75, 0.00, 90.25, 'card', 'completed');
INSERT INTO public.sales VALUES (316, 'INV-20261023-0005', 'vU69zslJEmQU92wSeTBip7TvHA5gyDWy', 2, 1, NULL, 201, 0, 0.00, 6, 207, 2, '2026-10-23 07:58:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (317, 'INV-20261023-0006', '2mKDFQLHwrFmMbD1K0mgzNkeHRdOmCSz', 2, 1, NULL, 207, 0, 0.00, 6, 213, 2, '2026-10-23 08:14:00', 610.00, 0.00, 0.00, 610.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (318, 'INV-20261023-0007', 'xOL7exILo_xNfgPBT6UJUj9eiwjfAfMY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 09:35:00', 408.00, 20.40, 0.00, 387.60, 'cash', 'completed');
INSERT INTO public.sales VALUES (319, 'INV-20261023-0008', 'P2Yn4Cb7NfZcIm8WrDfQ9qDwPW_JvU27', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 10:50:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (320, 'INV-20261023-0009', 'EmG9M-Ysqbhrk02_O4Oqkx7R0cBFHF9p', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 13:19:00', 165.00, 0.00, 0.00, 165.00, 'card', 'completed');
INSERT INTO public.sales VALUES (321, 'INV-20261023-0010', 'eJ5WaGFtTDVWPVSV98h8vKV5jj38cdvm', 2, 1, NULL, 213, 0, 0.00, 0, 213, 2, '2026-10-23 13:26:00', 63.00, 0.00, 0.00, 63.00, 'card', 'completed');
INSERT INTO public.sales VALUES (322, 'INV-20261023-0011', 'fkMTKuRL2b6XH2YTwf-E9R32kxoPTQ-Y', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-23 14:37:00', 279.00, 0.00, 0.00, 279.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (323, 'INV-20261024-0001', 'dqm6K9NwgYLOBJF7lRgfTdM_vhcVSmsw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 06:31:00', 370.00, 0.00, 0.00, 370.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (324, 'INV-20261024-0002', '1BAcLmvP2c1TszfJ9HmYH1Nq6oPR0tkO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 06:39:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (325, 'INV-20261024-0003', 'o6WCuux91yMPsfcS4w4kVgS5b4Ec8_c4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 07:32:00', 465.00, 0.00, 0.00, 465.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (326, 'INV-20261024-0004', 'zUBICJ-n9G98N7fAMEiosagLQnzt9vQB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 08:58:00', 84.00, 0.00, 0.00, 84.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (327, 'INV-20261024-0005', 'UtBxDsCRVEwfWffsk-CP_IdDzfi7j16G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 09:25:00', 605.00, 0.00, 0.00, 605.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (328, 'INV-20261024-0006', 'DolMXPbe3FdynSCXYC1pt5hGd-nSkNuC', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-24 11:43:00', 327.00, 0.00, 0.00, 327.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (329, 'INV-20261024-0007', 'gIdEGuWtIofYz6tLtyJ2ikgXlUzi8Lv5', 3, 1, NULL, 217, 0, 0.00, 3, 220, 1, '2026-10-24 15:33:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (330, 'INV-20261024-0008', '5MV2uOV9G9lAoloR3FmAJNYWrSD0xT86', 2, 1, NULL, 213, 0, 0.00, 0, 213, 1, '2026-10-24 15:42:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (331, 'INV-20261025-0001', 'LO9RNVbgyP42FT9QnXgFWxlQGWJ8gAwb', 3, 1, NULL, 220, 0, 0.00, 2, 222, 2, '2026-10-25 04:30:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (332, 'INV-20261025-0002', 'iJiMnPdaePznm1NiB4IYGzYnR47qlvBw', 2, 1, NULL, 213, 0, 0.00, 3, 216, 2, '2026-10-25 06:20:00', 380.00, 0.00, 0.00, 380.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (333, 'INV-20261025-0003', 'vO0hz_oYRl9ZKJJeRTZdlKl2Ek_agfIg', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-25 10:31:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (334, 'INV-20261025-0004', 'f3C_A7iSr-PS_NzbSpNuwHeRKWP6OQxe', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-25 11:36:00', 960.00, 0.00, 0.00, 960.00, 'card', 'completed');
INSERT INTO public.sales VALUES (335, 'INV-20261025-0005', '2bEC5U19vA1P7SS-eyIocKAvAHAFfGfb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-25 12:30:00', 335.00, 0.00, 0.00, 335.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (336, 'INV-20261025-0006', '8BFY9NS_f-OVLUPIS36nh6iaHMZkbepr', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-25 13:02:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (337, 'INV-20261025-0007', '5xC5VD6JbdmSRUUJDJg0ZIr9wN8clRib', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-25 13:39:00', 845.00, 0.00, 0.00, 845.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (338, 'INV-20261025-0008', 'qC2R3Ki0cdZWykgHsfAOQ1SxzatLxjFU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-25 15:39:00', 246.00, 0.00, 0.00, 246.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (339, 'INV-20261026-0001', 'arfumUylo86WKLe7sJicNSXaIx63yizC', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 05:32:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (340, 'INV-20261026-0002', 'Gq85SH2Btl57vefNOA6KdstwpR25_fVe', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 06:10:00', 303.00, 0.00, 0.00, 303.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (341, 'INV-20261026-0003', '747WFHp7s51B-cEg3m8S7k1EV9dToap4', 3, 1, NULL, 222, 0, 0.00, 6, 228, 2, '2026-10-26 07:48:00', 635.00, 0.00, 0.00, 635.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (342, 'INV-20261026-0004', 'RKLJ3JxHA2Vz77puiSliU_G2Y0Vne6y6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 09:31:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (343, 'INV-20261026-0005', 'NlSN2WZOl3TA_NtZWiNYJGY_znhTSzmX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 09:39:00', 39.00, 0.00, 0.00, 39.00, 'online', 'completed');
INSERT INTO public.sales VALUES (344, 'INV-20261026-0006', 'nbAI2pBcwEkeHM9zKgrGzWXiYzHgNYLB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 12:58:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (345, 'INV-20261026-0007', 'vwVN089f3OX-D3e6acBwGezMk6qr4qYb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-26 14:00:00', 667.00, 0.00, 0.00, 667.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (346, 'INV-20261026-0008', 'CV9xK8BcBK-xVZkpnC-Z4irllJWL0vgH', 2, 1, NULL, 216, 0, 0.00, 5, 221, 2, '2026-10-26 14:54:00', 598.00, 0.00, 0.00, 598.00, 'online', 'completed');
INSERT INTO public.sales VALUES (347, 'INV-20261027-0001', '0gGSl-HPs8amTp1eygmiFEk7a4G4vtvg', 2, 1, NULL, 221, 0, 0.00, 10, 231, 2, '2026-10-27 04:31:00', 1068.00, 0.00, 0.00, 1068.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (348, 'INV-20261027-0002', 'd-UQqYdvife0hPnSvs7unJ0FKPBAnC29', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 04:54:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (349, 'INV-20261027-0003', 'ilQ_0cZF7Fu2RctaKL1lBSqGIavgxPGg', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 05:16:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (350, 'INV-20261027-0004', 'ZEDS1hsncA2ys-hRDq6t4UlRHPUDcEVN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 06:37:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (351, 'INV-20261027-0005', 'PlTHoIOuJLyZWcxRWDYqZT-T1DlJiCur', 3, 1, NULL, 228, 0, 0.00, 1, 229, 2, '2026-10-27 06:46:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (352, 'INV-20261027-0006', 'MoXmxBQiyYBlvvva1gSaarDJ7OWo9f9w', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 08:27:00', 910.00, 0.00, 0.00, 910.00, 'online', 'completed');
INSERT INTO public.sales VALUES (353, 'INV-20261027-0007', 'NPdBoftXYI5ZrgATw2VNhwRKlPE1DnnG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 10:27:00', 798.00, 0.00, 0.00, 798.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (354, 'INV-20261027-0008', 'znF2-Nb3epQZhWjNJLwM9fUp4QQNu1mQ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 10:35:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (355, 'INV-20261027-0009', 'Pc0T8j8stuoZuJt5pSf0rZW_qFg0cXUB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-27 15:16:00', 335.00, 0.00, 0.00, 335.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (356, 'INV-20261028-0001', 'xOkvuhA_4W8A-NuhVFa12Kb8-g6k7mck', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 04:12:00', 802.00, 0.00, 0.00, 802.00, 'card', 'completed');
INSERT INTO public.sales VALUES (357, 'INV-20261028-0002', 'JA-THQaiyHs8RR4U5QKLK5dAdIH2kzP1', 3, 1, NULL, 229, 0, 0.00, 6, 235, 2, '2026-10-28 05:20:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (358, 'INV-20261028-0003', 'Ka4NNRR22Iaq5q-OASSVwWs6yH8FSEIZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 05:29:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (359, 'INV-20261028-0004', 'ruhPUCdytT7RuzEFxRoHp2VJALFXJja0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 06:03:00', 63.00, 0.00, 0.00, 63.00, 'online', 'completed');
INSERT INTO public.sales VALUES (360, 'INV-20261028-0005', 'tlhpQRafx-PJWZlWgyEAL2noA-m7nwH_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 07:17:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (361, 'INV-20261028-0006', 'W0am7HlOZK96BBX5ulXB6xQ7LBGl1vls', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 11:04:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (362, 'INV-20261028-0007', 'EcXCozBSA0y-PTcQnAy2Co9dzaSC2iPO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 13:08:00', 785.00, 0.00, 0.00, 785.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (363, 'INV-20261028-0008', 'voRFIluqsNIMN8taH-955w74LXd3Rh0o', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 14:03:00', 1169.00, 0.00, 0.00, 1169.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (364, 'INV-20261028-0009', 'lix6vIPcYn5zb07VWmypicEnhagvbhX8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-28 14:42:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (365, 'INV-20261029-0001', '-H54PqQpwNcGf_D3duzUs8lweuQP794d', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-29 05:07:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (366, 'INV-20261029-0002', 'ay2J0pfjLDyvvmr3t63O0vLmi6IX8u8x', 2, 1, NULL, 231, 0, 0.00, 5, 236, 2, '2026-10-29 06:17:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (367, 'INV-20261029-0003', 'KZUnHETsk5Iua0vHNRWd9SDWvmGo91L8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-29 06:47:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (368, 'INV-20261029-0004', 'ffeGH_iu43TvaJBJeK8T5MAaWGF1D_38', 3, 1, NULL, 235, 0, 0.00, 2, 237, 1, '2026-10-29 06:57:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (369, 'INV-20261029-0005', 'lKLjhTYXYpX3jlK9rIk_2QF1Vvs_0dBW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-29 11:06:00', 299.00, 0.00, 0.00, 299.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (370, 'INV-20261029-0006', 'Od5YJHWToVe4pp_El0TOMYnUOuxLLMOw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-29 11:47:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (371, 'INV-20261029-0007', 'sMAqyEriIDqfi2yamhfVyICiVd1hSpc-', 3, 1, NULL, 237, 0, 0.00, 6, 243, 1, '2026-10-29 12:16:00', 678.00, 0.00, 0.00, 678.00, 'card', 'completed');
INSERT INTO public.sales VALUES (372, 'INV-20261029-0008', 'k2A9aRNx1YSt7-cPAhkWmiRHeBAOok7j', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-29 12:37:00', 637.00, 0.00, 0.00, 637.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (373, 'INV-20261029-0009', '6jmF9r0CiJdMSwdlg-twWN2B4hdZ1abg', 3, 1, NULL, 243, 0, 0.00, 43, 286, 2, '2026-10-29 14:08:00', 4303.00, 0.00, 0.00, 4303.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (374, 'INV-20261030-0001', 'dlOXtZz33Ii9Kbp7KPY--sxh95QwRiYW', 3, 1, NULL, 286, 0, 0.00, 2, 288, 2, '2026-10-30 04:58:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (375, 'INV-20261030-0002', 'r-bg_TEFlCfB5V-QKYfD_CBDqlojqQtz', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-30 05:05:00', 792.00, 0.00, 0.00, 792.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (376, 'INV-20261030-0003', 'Ws5_-M14NBP69BfWNTz4tKBAtDWI1691', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-30 09:51:00', 165.00, 0.00, 0.00, 165.00, 'card', 'completed');
INSERT INTO public.sales VALUES (377, 'INV-20261030-0004', '7BSKjHzGzDjXd3XTbDPOVY-rek42zf52', 2, 1, NULL, 236, 0, 0.00, 5, 241, 2, '2026-10-30 11:08:00', 588.00, 29.40, 0.00, 558.60, 'cash', 'completed');
INSERT INTO public.sales VALUES (378, 'INV-20261030-0005', 'FVbGMoROHWGcqwv5SfXP1FnLhOMQPG33', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-30 13:34:00', 158.00, 0.00, 0.00, 158.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (379, 'INV-20261030-0006', 'b_b3FwtIMN4pI3o2e0RFvTw4mVU49J8D', 2, 1, NULL, 241, 0, 0.00, 6, 247, 2, '2026-10-30 15:11:00', 630.00, 0.00, 0.00, 630.00, 'card', 'completed');
INSERT INTO public.sales VALUES (380, 'INV-20261030-0007', 'JJX9A0d01SygG8nXefUrRojtCDmwFNmu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-30 15:33:00', 399.00, 0.00, 0.00, 399.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (381, 'INV-20261030-0008', 'U8d5ukYWznXUCNI4gagYlEr2TF9WjTnY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-30 15:37:00', 645.00, 0.00, 0.00, 645.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (382, 'INV-20261031-0001', 'mKxkx6hTRQQQAzBNr4mCojxGmJh4Z-2N', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-31 04:04:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (383, 'INV-20261031-0002', 'RvLnLyssgnlpOHcYxxhMM9HmW0yn_Fyv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-31 04:55:00', 689.00, 0.00, 0.00, 689.00, 'card', 'completed');
INSERT INTO public.sales VALUES (384, 'INV-20261031-0003', '4bHKfrvjTu35hxnaWir-NRB8q1xErV74', 2, 1, NULL, 247, 0, 0.00, 2, 249, 2, '2026-10-31 05:22:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (385, 'INV-20261031-0004', '3YH9AvJjKmoSwdG6qfSY8DQufBZp50Bp', 3, 1, NULL, 288, 0, 0.00, 3, 291, 2, '2026-10-31 07:19:00', 396.00, 0.00, 0.00, 396.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (386, 'INV-20261031-0005', 'L5m_6hin7uDFKe5-LDO7qMMJofEGXYbY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 10:53:00', 815.00, 0.00, 0.00, 815.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (387, 'INV-20261031-0006', 'Rb8dQ74Br8jBvNmbvYOgQzgWygx9x8yi', 3, 1, NULL, 291, 0, 0.00, 0, 291, 2, '2026-10-31 12:21:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (388, 'INV-20261031-0007', 'R1T7JFAq1np8RQho36JUJO0-dP6P22fu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-10-31 13:43:00', 476.00, 0.00, 0.00, 476.00, 'card', 'completed');
INSERT INTO public.sales VALUES (389, 'INV-20261101-0001', 'eiyKDI6T5FEJ8SMfMXcTaFwtIAZhP_9-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 04:49:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (390, 'INV-20261101-0002', 'HvftEYPi4xKohsk1cCD9bp2PbBD1FVQ1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 05:56:00', 745.00, 0.00, 0.00, 745.00, 'card', 'completed');
INSERT INTO public.sales VALUES (391, 'INV-20261101-0003', 'NF304k9ePW5Fe7I4bEssX3HCS2qNivXz', 2, 1, NULL, 249, 0, 0.00, 0, 249, 2, '2026-11-01 06:06:00', 54.00, 0.00, 0.00, 54.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (392, 'INV-20261101-0004', 'x9atqqatjIKqmEHsdTCLWIWaGTF0JDok', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 07:49:00', 84.00, 0.00, 0.00, 84.00, 'card', 'completed');
INSERT INTO public.sales VALUES (393, 'INV-20261101-0005', 'qQNc-wwMP4J5pWRzmARjz9Dtkg122OP6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 11:08:00', 195.00, 0.00, 0.00, 195.00, 'card', 'completed');
INSERT INTO public.sales VALUES (394, 'INV-20261101-0006', '4LX9wTimNURDProx5ho1hWg6O74kReg-', 2, 1, NULL, 249, 0, 0.00, 3, 252, 2, '2026-11-01 11:10:00', 345.00, 0.00, 0.00, 345.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (395, 'INV-20261101-0007', 'tIfY_kc1pgzDCgeIOiffKe7CjZX4pjhz', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 12:05:00', 680.00, 0.00, 0.00, 680.00, 'card', 'completed');
INSERT INTO public.sales VALUES (396, 'INV-20261101-0008', 'txXpFsazRJC7sGdrkJJj-SD6ZxSTWZ-s', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 12:55:00', 272.00, 0.00, 0.00, 272.00, 'online', 'completed');
INSERT INTO public.sales VALUES (397, 'INV-20261101-0009', 'MXX1UVd2ycvDZgAM1mU--1Iai6BTZkRh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 13:07:00', 705.00, 0.00, 0.00, 705.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (398, 'INV-20261101-0010', 'nH06v6O9m2cMm35_Dtx6C6vGK4e2aRIZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-01 13:21:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (399, 'INV-20261102-0001', 'LY68P8GQ24-E48QtSNfSRfmyx7n6lwVy', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-02 05:46:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (400, 'INV-20261102-0002', '97pOtuEMaCzKRDjcpFyUyCqbINoQ0lH5', 2, 1, NULL, 252, 0, 0.00, 0, 252, 2, '2026-11-02 05:55:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (401, 'INV-20261102-0003', 'hrxCZte3Nka3XYu3LEQpToFD6mB2ubI0', 3, 1, NULL, 291, 0, 0.00, 5, 296, 1, '2026-11-02 07:05:00', 550.00, 0.00, 0.00, 550.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (402, 'INV-20261102-0004', 'E7WjloKg0GpFWZ2hVLVvi4EP6bg8bN4l', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-02 08:27:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (403, 'INV-20261102-0005', 'cJLmwb_28fjQ0Frdy6LiC2ToglVQvXiA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-02 09:50:00', 372.00, 0.00, 0.00, 372.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (404, 'INV-20261102-0006', 'FSXsm7YQAg4ZUpMD2zwvTObpKBmp3cH8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-02 10:06:00', 1490.00, 0.00, 0.00, 1490.00, 'card', 'completed');
INSERT INTO public.sales VALUES (405, 'INV-20261102-0007', 'UMda4SBDGR5rGZIQCxHtcYq0fvxBZu7K', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-02 12:14:00', 165.00, 0.00, 0.00, 165.00, 'online', 'completed');
INSERT INTO public.sales VALUES (406, 'INV-20261102-0008', 'CqaIJ6Q-ROyDC7n6vMICs6xuPj0F-xpF', 3, 1, NULL, 296, 0, 0.00, 3, 299, 2, '2026-11-02 15:46:00', 351.00, 0.00, 0.00, 351.00, 'card', 'completed');
INSERT INTO public.sales VALUES (407, 'INV-20261103-0001', 'JNBRaxCFCVyJBC-mQHjWzJqV4P720Xoh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-03 04:46:00', 430.00, 0.00, 0.00, 430.00, 'card', 'completed');
INSERT INTO public.sales VALUES (408, 'INV-20261103-0002', 'bsFiRRY74yS7gPcETV_uWDceP915kPDW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-03 05:30:00', 1095.00, 0.00, 0.00, 1095.00, 'card', 'completed');
INSERT INTO public.sales VALUES (409, 'INV-20261103-0003', 'AuESmxNhIpv9yefikuoA9isdK8HnKxxK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 05:45:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (410, 'INV-20261103-0004', 'K-RaIWeEuO0JykI-JaQHGZua50cClAZ_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-03 10:52:00', 578.00, 0.00, 0.00, 578.00, 'card', 'completed');
INSERT INTO public.sales VALUES (411, 'INV-20261103-0005', 'jy2eY3dcIgqUMILfHRGDhsQflOsQVJZE', 3, 1, NULL, 299, 0, 0.00, 3, 302, 1, '2026-11-03 11:43:00', 352.00, 0.00, 0.00, 352.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (412, 'INV-20261103-0006', 'DfOGAgofILi4ARKFJdhfD-AJbfg5Za0D', 3, 1, NULL, 302, 0, 0.00, 3, 305, 2, '2026-11-03 11:45:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (413, 'INV-20261103-0007', '__cTzflsNWpwLfFFBnxoawrYwL5yJJmN', 2, 1, NULL, 252, 0, 0.00, 2, 254, 2, '2026-11-03 14:18:00', 215.00, 0.00, 0.00, 215.00, 'online', 'completed');
INSERT INTO public.sales VALUES (414, 'INV-20261103-0008', 'hUq6xuYRh9ftkj52Lf8rpIkWITBUU4uS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-03 14:48:00', 370.00, 0.00, 0.00, 370.00, 'online', 'completed');
INSERT INTO public.sales VALUES (415, 'INV-20261103-0009', 'CVCv5RDmG3wvC1-Sa8st6hkKLMPnb1XU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 15:10:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (416, 'INV-20261104-0001', 'EMYYovko14fHNhylnoppvOI58YbYHPpa', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-04 05:46:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (417, 'INV-20261104-0002', 'vwlhy_Ixf8hRt1cUbjwNhgwjmFp3stQ2', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-04 05:58:00', 303.00, 0.00, 0.00, 303.00, 'card', 'completed');
INSERT INTO public.sales VALUES (418, 'INV-20261104-0003', 'PhyvY7d6ACqwq37pLsVDnT97Rh2R2iHg', 2, 1, NULL, 254, 0, 0.00, 4, 258, 2, '2026-11-04 07:25:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (419, 'INV-20261104-0004', '7HfEj0FN5qXqPNB5W2PAwK_LAPssaGzq', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-04 09:01:00', 1005.00, 0.00, 0.00, 1005.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (420, 'INV-20261104-0005', '3rgs65s3oUtjVnRQeEIzEYGXr_YW7Lyo', 2, 1, NULL, 258, 0, 0.00, 4, 262, 2, '2026-11-04 11:08:00', 447.00, 0.00, 0.00, 447.00, 'online', 'completed');
INSERT INTO public.sales VALUES (421, 'INV-20261104-0006', 'm-joIt3tVoIJc2NJol4iVdIsEww4-bt1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-04 15:05:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (422, 'INV-20261104-0007', '-Give_zr5QGEI_hYsw7C4AnyBitKoHXQ', 3, 1, NULL, 305, 0, 0.00, 2, 307, 2, '2026-11-04 15:30:00', 242.00, 0.00, 0.00, 242.00, 'card', 'completed');
INSERT INTO public.sales VALUES (423, 'INV-20261104-0008', 'KyQuxBMbsCgpJTGeE_LqnLvVNgFJKryy', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-04 15:58:00', 930.00, 0.00, 0.00, 930.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (424, 'INV-20261105-0001', 'wdElCGgrNLtiDcQX7o5jxYISw9izNDv9', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 04:40:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (425, 'INV-20261105-0002', 'xgyUVvTiRgUCf34meZIqqq4mHBsucaqn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 06:44:00', 95.00, 4.75, 0.00, 90.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (426, 'INV-20261105-0003', 'ehIOkVRu2MKhVxNOf-FXe1UQQARx4ZiG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 07:18:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (427, 'INV-20261105-0004', 'hKjItkpJw9DAYp_MqIQBm0RgOwhpChJE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 08:06:00', 112.00, 0.00, 0.00, 112.00, 'online', 'completed');
INSERT INTO public.sales VALUES (428, 'INV-20261105-0005', 'n31WYig2ivp5o1XG31Ed0mKEpCspa3q8', 3, 1, NULL, 307, 0, 0.00, 0, 307, 2, '2026-11-05 08:17:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (429, 'INV-20261105-0006', 'vcFRCLiH3GJ3Llxd9vxpZ39PBdf40xpH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 11:05:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (430, 'INV-20261105-0007', 'gMq4kx6u_utxjlm9nq5_iNiSGcrg-nl5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 12:22:00', 603.00, 0.00, 0.00, 603.00, 'card', 'completed');
INSERT INTO public.sales VALUES (431, 'INV-20261105-0008', 'MSTKWE1TezTvTXW3I2eLOyosgGoPr2Pn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 12:46:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (432, 'INV-20261105-0009', 'UDtuP-cODFwsUUxLfrOKq_C_028Acf0M', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 12:58:00', 570.00, 0.00, 0.00, 570.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (433, 'INV-20261105-0010', 'DDeFThsQnUSVfGNU9WC_uM25kkJ7e7K3', 2, 1, NULL, 262, 0, 0.00, 38, 300, 2, '2026-11-05 13:34:00', 4070.00, 203.50, 0.00, 3866.50, 'card', 'completed');
INSERT INTO public.sales VALUES (434, 'INV-20261105-0011', 'Vvu-zNt4MwQRBYGmlUTij3jBCpp5CAUn', 2, 1, NULL, 300, 0, 0.00, 2, 302, 2, '2026-11-05 14:48:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (435, 'INV-20261105-0012', 'Lo4EnNExG_VoLvexxZF7SRuYjrz36kwV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-05 15:19:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (436, 'INV-20261106-0001', 'zZy5W_d2DzUSH1wZ7zf_Y89aFRIiTHhk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 04:11:00', 254.00, 0.00, 0.00, 254.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (437, 'INV-20261106-0002', 'F9e9uIDLb92gLHiMwDMnbmMTuw0fyoNM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-06 11:41:00', 593.00, 0.00, 0.00, 593.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (438, 'INV-20261106-0003', 'iq24SJbdM-7o7eWP6cVrWijL1cEC-QOX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 11:50:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (439, 'INV-20261106-0004', 'AqZsjTYa8efrR8kvxQfZsF1sUQDRBLtW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-06 12:05:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (440, 'INV-20261106-0005', 'jEdy--XM3XxUWt7Z2E7fqwImB2NdxF8S', 2, 1, NULL, 302, 0, 0.00, 1, 303, 2, '2026-11-06 13:07:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (441, 'INV-20261106-0006', 'ZVLSV9Z3HXTcWAeMDUGDQyxPA-FA-gIh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-06 13:10:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (442, 'INV-20261106-0007', 'Uj3upZXbAd-kLOrC5WqL30ps3tzZtXoG', 3, 1, NULL, 307, 0, 0.00, 2, 309, 2, '2026-11-06 13:31:00', 225.00, 0.00, 0.00, 225.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (443, 'INV-20261106-0008', 'SSzXBNkFYgPZzkylJCoi5ok6TDM1otcg', 3, 1, NULL, 309, 0, 0.00, 9, 318, 2, '2026-11-06 14:21:00', 930.00, 0.00, 0.00, 930.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (444, 'INV-20261106-0009', 'ELL-deVY0qQdpU5o5rskqtnm6QoiWE7d', 2, 1, NULL, 303, 0, 0.00, 6, 309, 2, '2026-11-06 14:49:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (445, 'INV-20261106-0010', 'M6UqQZyEla8hxBKDcxiDEBKc1_jYN9ZZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-06 15:57:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (446, 'INV-20261107-0001', '4ITuScuc8ZS1VsDBrPgPrpCAnpjnutcy', 3, 1, NULL, 318, 0, 0.00, 4, 322, 1, '2026-11-07 05:17:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (447, 'INV-20261107-0002', 'CpfCvYIBJR1xK-QjgnDwBBBN2InH3tts', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-07 08:47:00', 84.00, 0.00, 0.00, 84.00, 'card', 'completed');
INSERT INTO public.sales VALUES (448, 'INV-20261107-0003', '9DcKZDCGD0WZ4AZXbiYatR30cPIpo-Rf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-07 09:20:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (449, 'INV-20261107-0004', 'umnY9uwOHERw56K9e4BQTCmPu7NgUU_a', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-07 09:25:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (450, 'INV-20261107-0005', 'uFvS0UK3TnJd11sfALjo9ySOIGu2IETw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-07 10:07:00', 440.00, 0.00, 0.00, 440.00, 'card', 'completed');
INSERT INTO public.sales VALUES (451, 'INV-20261107-0006', '7OPYxBewyZJQRqwm2dPPQMSRWJkSrarM', 2, 1, NULL, 309, 0, 0.00, 2, 311, 2, '2026-11-07 10:08:00', 285.00, 0.00, 0.00, 285.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (452, 'INV-20261107-0007', 'SvfXYNJUhcXn6LfRx0DpNMnDiiZ-rEPz', 3, 1, NULL, 322, 0, 0.00, 0, 322, 2, '2026-11-07 13:39:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (453, 'INV-20261107-0008', 'fxON22qpohZQX7S0xjcMUZWWdBFckLMv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-07 14:04:00', 564.00, 0.00, 0.00, 564.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (454, 'INV-20261108-0001', 'U4VrsLRXqD8CSBSASs4enEPyNhbjSour', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 05:45:00', 290.00, 0.00, 0.00, 290.00, 'card', 'completed');
INSERT INTO public.sales VALUES (455, 'INV-20261108-0002', 'qtpx4OWmicpSWmhjKq-Kxuk8E5qrrtDg', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 06:49:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (456, 'INV-20261108-0003', 'nYzeRLur2gctxcILNKZ2XVcC_8AhcsQ6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 07:57:00', 236.00, 0.00, 0.00, 236.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (457, 'INV-20261108-0004', 'TIc1OlHJPnAOBsGNiw-msjVaqKBOoe4V', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 10:37:00', 635.00, 0.00, 0.00, 635.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (458, 'INV-20261108-0005', 'kfF14AaAuhrd19iymn78yl1G5DHrUlO6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 12:18:00', 214.00, 10.70, 0.00, 203.30, 'card', 'completed');
INSERT INTO public.sales VALUES (459, 'INV-20261108-0006', 'cvlozufvrDrho74F2BBBZXvjLRMvqyHL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 12:49:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (460, 'INV-20261108-0007', '8ZpSL1jWkZZWOf5Z04yVlF94TAToOhek', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-08 13:52:00', 247.00, 0.00, 0.00, 247.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (461, 'INV-20261109-0001', 'HZurDJL21yZLdYrKfXA3KMlOHQjdSnpR', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 06:33:00', 1075.00, 0.00, 0.00, 1075.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (462, 'INV-20261109-0002', 'CADvXC2xxVOYNEpLEXzaLro1FzlV-F4p', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 06:51:00', 750.00, 0.00, 0.00, 750.00, 'card', 'completed');
INSERT INTO public.sales VALUES (463, 'INV-20261109-0003', 'n1jaeEcE__Txf8Q5n-vCG5V9NqkyVeXf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 07:54:00', 63.00, 0.00, 0.00, 63.00, 'online', 'completed');
INSERT INTO public.sales VALUES (464, 'INV-20261109-0004', '8EGLTs3MfZRlLvBzyB5TAWo92SsuNbqD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 07:55:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (465, 'INV-20261109-0005', '_-hrEzQSiUYRadiqt8vY1-TajgsFvADj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 13:04:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (466, 'INV-20261109-0006', 'UlmNQy4eZ85OX6rus-z8KtEu33fzHzlk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 14:15:00', 832.00, 0.00, 0.00, 832.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (467, 'INV-20261109-0007', '4-ne51YzHKI9JwvCWh317-7J8JTidZhi', 3, 1, NULL, 322, 0, 0.00, 9, 331, 2, '2026-11-09 14:21:00', 974.00, 0.00, 0.00, 974.00, 'online', 'completed');
INSERT INTO public.sales VALUES (468, 'INV-20261109-0008', 'cWgcIjnOWc0SAh_3p527tXju5Wv69yJ2', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-09 15:34:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (469, 'INV-20261110-0001', 'kszKhg_zb815XmAk0YAHuWmaR5tWWJT6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-10 05:33:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (470, 'INV-20261110-0002', 'hvPC4NaWwr1BU7NPwWgevMAz1All1ZXg', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-10 07:03:00', 508.00, 0.00, 0.00, 508.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (471, 'INV-20261110-0003', 'zKCTQ_ILg1mHUcTW9p_GQMf6800lPs18', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-10 08:29:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (472, 'INV-20261110-0004', 'nYm_HmHhZHcjPPCHffI77ZePqwrqr8hz', 3, 1, NULL, 331, 0, 0.00, 5, 336, 2, '2026-11-10 10:47:00', 592.00, 0.00, 0.00, 592.00, 'card', 'completed');
INSERT INTO public.sales VALUES (473, 'INV-20261110-0005', 'r8cHB83LB8e_zJuGK3KjLorPEnVcxwVc', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-10 11:37:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (474, 'INV-20261110-0006', 'J8nVB5n1geE3E0mg4NsnsclSumV9E7sn', 2, 1, NULL, 311, 0, 0.00, 6, 317, 2, '2026-11-10 13:23:00', 620.00, 0.00, 0.00, 620.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (475, 'INV-20261110-0007', 'f9Chj3Y4pFIJsam2htEXfMp5TxuQe3V5', 2, 1, NULL, 317, 0, 0.00, 4, 321, 2, '2026-11-10 14:26:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (476, 'INV-20261110-0008', 'X2jTwlPKYiZ0bpFnHHLyF3IA3iO6hm_2', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-10 14:28:00', 668.00, 0.00, 0.00, 668.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (477, 'INV-20261111-0001', 'ZkA0Kfc4rzwtkDUyClDweIAyebO8Q8DM', 3, 1, NULL, 336, 0, 0.00, 5, 341, 2, '2026-11-11 05:09:00', 575.00, 0.00, 0.00, 575.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (478, 'INV-20261111-0002', 'rOy79FhlAfOFDa3aLKLt25-Oc8RMZlek', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 08:14:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (479, 'INV-20261111-0003', 'AwLI3SdgKMj8kCbM_fbf3GiEM44hjFqL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-11 09:23:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (480, 'INV-20261111-0004', 'dJEi-YlYByilV8SmHgyeZ3Quyc-khJTZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 09:55:00', 254.00, 0.00, 0.00, 254.00, 'online', 'completed');
INSERT INTO public.sales VALUES (481, 'INV-20261111-0005', 'rGREGe3cFXqZ0KkzMtV4XIF4qDNZYth4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 10:53:00', 407.00, 0.00, 0.00, 407.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (482, 'INV-20261111-0006', 'PYA4OGp2uRvD4nvbnyTFSKhLqxDNoPJn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 11:49:00', 1320.00, 0.00, 0.00, 1320.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (483, 'INV-20261111-0007', 'myKawK79B-dD1WQO4exUfkurlW92d-kK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 12:35:00', 48.00, 0.00, 0.00, 48.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (484, 'INV-20261111-0008', 'v75FNQPR9FYOMPSwBks3-GS9FaC9SQWQ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 13:27:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (485, 'INV-20261111-0009', 'jLymc3lURqChfbDFm9d8BWYbwB7tQUgS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-11 15:50:00', 323.00, 0.00, 0.00, 323.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (486, 'INV-20261112-0001', 'AVj8BNJPDBoAWtZLAm1felAzkt0V9dRH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 04:12:00', 330.00, 0.00, 0.00, 330.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (487, 'INV-20261112-0002', 'OP_UL6K1ws0GYOh4SBYuImkD54XQNN-y', 3, 1, NULL, 341, 0, 0.00, 1, 342, 2, '2026-11-12 05:42:00', 112.00, 0.00, 0.00, 112.00, 'card', 'completed');
INSERT INTO public.sales VALUES (488, 'INV-20261112-0003', 'Ay80ERL47rvYDXFk6MugSDn5qC9VXgQ8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 07:11:00', 355.00, 0.00, 0.00, 355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (489, 'INV-20261112-0004', 'rs5tP4-zIbgjHx919FA_7Ov6Oul87ocV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 10:13:00', 111.00, 0.00, 0.00, 111.00, 'card', 'completed');
INSERT INTO public.sales VALUES (490, 'INV-20261112-0005', 'qKBewNWpy3ego1gqmYvv7tc4tn9EItn4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 10:14:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (491, 'INV-20261112-0006', 'Sb1Tsp9FNBmfGNmhGgWSh0vjwL5I2D4i', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 10:47:00', 750.00, 0.00, 0.00, 750.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (492, 'INV-20261112-0007', 'tIUlbv9blqlA0ysJqjUoeDzQgzZx3_kM', 2, 1, NULL, 321, 0, 0.00, 1, 322, 2, '2026-11-12 11:48:00', 130.00, 0.00, 0.00, 130.00, 'online', 'completed');
INSERT INTO public.sales VALUES (493, 'INV-20261112-0008', '9asvNDs88cRKW_wLCNdmx5qELzBobcJ6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-12 12:09:00', 674.00, 0.00, 0.00, 674.00, 'online', 'completed');
INSERT INTO public.sales VALUES (494, 'INV-20261113-0001', 'CGa8br4Qku9V1jkdb4gqxG4c48r2LYSV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-13 05:13:00', 366.00, 0.00, 0.00, 366.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (495, 'INV-20261113-0002', 'WKuCcVT0BFiyV3ajXtWjan8DuNZ8FErk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-13 05:20:00', 760.00, 0.00, 0.00, 760.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (496, 'INV-20261113-0003', 'e92c6iINscvRuKzp8pvHOi7WYFv4BZvv', 2, 1, NULL, 322, 0, 0.00, 6, 328, 2, '2026-11-13 06:04:00', 668.00, 0.00, 0.00, 668.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (497, 'INV-20261113-0004', 'iLYopVqrW3R03DftKUQ6wy-NrT3rRIX8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-13 08:33:00', 1005.00, 0.00, 0.00, 1005.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (498, 'INV-20261113-0005', 'j9u0ymTKjk1AMXpChY-tcIyiB8_4cXnL', 2, 1, NULL, 328, 0, 0.00, 2, 330, 2, '2026-11-13 08:51:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (499, 'INV-20261113-0006', 'fVm9vE_-8CjNcaZfnDcAwMBpEw-etjJu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-13 14:01:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (500, 'INV-20261113-0007', 'WkRPozND60CNsWU2sZrV0fN28W_kp36l', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-13 14:55:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (501, 'INV-20261114-0001', 'DLmM_ODWTZaU6i0u2zJJVwGppuPak5w2', 2, 1, NULL, 330, 0, 0.00, 4, 334, 2, '2026-11-14 06:18:00', 476.00, 0.00, 0.00, 476.00, 'online', 'completed');
INSERT INTO public.sales VALUES (502, 'INV-20261114-0002', 'bFKdFOR4z141MaCY9AlAg28Bh0cF-xrb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-14 09:06:00', 825.00, 0.00, 0.00, 825.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (503, 'INV-20261114-0003', 'Cli1gJOJXXnJILZRke46q639avMXpq-F', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-14 09:52:00', 360.00, 18.00, 0.00, 342.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (504, 'INV-20261114-0004', 'L67UbYprd17ZyyzMg-Rb6VbR2B3iFrbM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-14 09:55:00', 242.00, 0.00, 0.00, 242.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (505, 'INV-20261114-0005', 'JdUvel7ZJXj7LSDwsXZnk17hW3AvZ1qO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-14 11:02:00', 3660.00, 183.00, 0.00, 3477.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (506, 'INV-20261114-0006', 'JBZ-EAv85SkUgtN_GVk79ZFpmB8RtvRr', 3, 1, NULL, 342, 0, 0.00, 3, 345, 2, '2026-11-14 12:07:00', 310.00, 0.00, 0.00, 310.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (507, 'INV-20261114-0007', 'MndnxZbfPwoHekCKgOVBnQsq-gZ-73W3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-14 14:46:00', 481.00, 0.00, 0.00, 481.00, 'card', 'completed');
INSERT INTO public.sales VALUES (508, 'INV-20261115-0001', 'pPEOD4eTuEkez-d45oEX1Pxhp_p2FdJN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-15 04:15:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (509, 'INV-20261115-0002', 'O3OwxHB3eSvejWOfhFA5Mf-IZ_tO2DZ8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-15 04:57:00', 120.00, 0.00, 0.00, 120.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (510, 'INV-20261115-0003', 'hMjI5WFmzgZZSUXkXMBSExXQEN8xcMYX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-15 06:35:00', 48.00, 2.40, 0.00, 45.60, 'cash', 'completed');
INSERT INTO public.sales VALUES (511, 'INV-20261115-0004', 'VOEb5b4lHzwUPbifj-UKwBzXpcH8PVJs', 3, 1, NULL, 345, 0, 0.00, 2, 347, 2, '2026-11-15 08:16:00', 240.00, 12.00, 0.00, 228.00, 'card', 'completed');
INSERT INTO public.sales VALUES (512, 'INV-20261115-0005', '0vnZoDhyEJD4gSQCg-GF07KXSgZfeG-w', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-15 08:35:00', 71.00, 0.00, 0.00, 71.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (513, 'INV-20261115-0006', 'dHswlg10VOq-QpiT3vsJQHiBJotdOf4L', 3, 1, NULL, 347, 0, 0.00, 7, 354, 1, '2026-11-15 10:20:00', 780.00, 39.00, 0.00, 741.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (514, 'INV-20261115-0007', '5S0_MrwTrWSH6xVBUek74A2SVh7c12JB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-15 10:34:00', 430.00, 0.00, 0.00, 430.00, 'card', 'completed');
INSERT INTO public.sales VALUES (515, 'INV-20261115-0008', 'kzeoxYTOKsHLuyE6Yoj67zCKaiSf2p8i', 2, 1, NULL, 334, 0, 0.00, 3, 337, 2, '2026-11-15 14:32:00', 309.00, 0.00, 0.00, 309.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (516, 'INV-20261116-0001', 'xQM2886CQd4uzhyB4YLFtoNYm5qKtc1U', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 05:01:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (517, 'INV-20261116-0002', 'nd3HFaSpeGJkcDHgPyvt_HGMGEd-T0Hm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 05:10:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (518, 'INV-20261116-0003', '-A6oTlwS6nDZmVVx8rMsy_0J6pEwoC9_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 05:33:00', 668.00, 0.00, 0.00, 668.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (519, 'INV-20261116-0004', 'e0ZaGyQexuxlXL_4nXC0Wxue15D6j0fH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 07:17:00', 418.00, 0.00, 0.00, 418.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (520, 'INV-20261116-0005', 'lliJY1XdjRIqhEcu7uXupIl1R53m2D8s', 2, 1, NULL, 337, 0, 0.00, 4, 341, 2, '2026-11-16 11:44:00', 429.00, 0.00, 0.00, 429.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (521, 'INV-20261116-0006', '_VabxFS8EX_2zpydj91rNPrjwiqrafGX', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 12:16:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (522, 'INV-20261116-0007', '1GsAEWv_B67P3DQ9JSCN8nft2mLk_F2A', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 12:19:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (523, 'INV-20261116-0008', 'fhTe25Z6ByUMV13Cmnqib0iW9FBWrs9s', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 13:40:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (524, 'INV-20261116-0009', 'W7OZoPkBQdSVOZdH01rxdCeccZPSgHVN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-16 15:44:00', 1370.00, 0.00, 0.00, 1370.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (525, 'INV-20261117-0001', 'tQL50J9cNrTUn82ky_NA0ifR_gy-SGFl', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-17 04:50:00', 555.00, 0.00, 0.00, 555.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (526, 'INV-20261117-0002', 'Kt3uWTL5IXD3pWNIOimfdt14kDURG9Si', 2, 1, NULL, 341, 0, 0.00, 6, 347, 2, '2026-11-17 07:14:00', 631.00, 0.00, 0.00, 631.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (527, 'INV-20261117-0003', 'Fq8q3_nLUWyyrL9RzR8pOTF7Ze0oPsRy', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 07:41:00', 215.00, 0.00, 0.00, 215.00, 'online', 'completed');
INSERT INTO public.sales VALUES (528, 'INV-20261117-0004', '52ZjdZRpZeiTZ5q_LZtiyVy8mpysn-Qo', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 10:00:00', 423.00, 0.00, 0.00, 423.00, 'online', 'completed');
INSERT INTO public.sales VALUES (529, 'INV-20261117-0005', 'pQV5MIjjZEwP7xAMZrLes1640MU5Tpad', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 10:09:00', 80.00, 0.00, 0.00, 80.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (530, 'INV-20261117-0006', 'RuT4SfoJvossfWPpjhZhE4vcuygkwJDw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 13:23:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (531, 'INV-20261117-0007', 'e1EvVAqP_q0pM1kb1mB23QKzwXu1jmdF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 13:31:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (532, 'INV-20261117-0008', 'jH5hNy3rebDqQhDVo2zPYlBe5kHryFB3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-17 14:31:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (533, 'INV-20261117-0009', 'RcsrsbDOgjwwE1rYsi_PG7caqY-gv19q', 3, 1, NULL, 354, 0, 0.00, 2, 356, 2, '2026-11-17 15:11:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (534, 'INV-20261117-0010', 'QpDLk8Udf4GyEqtdLhb7IL9N5TbcYNs6', 2, 1, NULL, 347, 0, 0.00, 9, 356, 2, '2026-11-17 15:30:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (535, 'INV-20261118-0001', 'oZWnmiDJ_OfYcD0zXIsiJt6SFAvzyIUY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 04:57:00', 390.00, 0.00, 0.00, 390.00, 'online', 'completed');
INSERT INTO public.sales VALUES (536, 'INV-20261118-0002', '2Msp0j4SLlhcajMdBW5xpiPBl5kFriht', 3, 1, NULL, 356, 0, 0.00, 1, 357, 2, '2026-11-18 05:19:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (537, 'INV-20261118-0003', '0L8taG2kH717i__Vq9_WsKA59BNOkC58', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 06:03:00', 670.00, 0.00, 0.00, 670.00, 'card', 'completed');
INSERT INTO public.sales VALUES (538, 'INV-20261118-0004', 'Qkm8Ji-xHp85yKLA6c7VVNp64-TKuh9-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 08:22:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (539, 'INV-20261118-0005', 'F23SeuiTWuIr7ks5Ip4PowlYFPRyuNIh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 10:04:00', 432.00, 0.00, 0.00, 432.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (540, 'INV-20261118-0006', '7Tlgwv9wdppABwHpgsEoZaEyhYTeVTA0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 13:12:00', 323.00, 0.00, 0.00, 323.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (541, 'INV-20261118-0007', 'f9fx74egy0wlcjVp0B2JLFvxpg5VHdCH', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 14:09:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (542, 'INV-20261118-0008', '9NpkAQjs8woUhDdIOYw7g-zxFwYa-0qh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 14:49:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (543, 'INV-20261118-0009', '5ezX_e1SAXoxRhiy5k2DUJIqX9I8hhE5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-18 15:29:00', 165.00, 0.00, 0.00, 165.00, 'card', 'completed');
INSERT INTO public.sales VALUES (544, 'INV-20261119-0001', 'xov5MRjqwihI7PFe6E01Spnlrd4ZLIx5', 3, 1, NULL, 357, 0, 0.00, 1, 358, 2, '2026-11-19 06:39:00', 193.00, 0.00, 0.00, 193.00, 'card', 'completed');
INSERT INTO public.sales VALUES (545, 'INV-20261119-0002', 'F0C4uFksl8wt_xgrmfy1l-Ka1Vb3hJkT', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-19 09:12:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (546, 'INV-20261119-0003', 'AMmDlgkCvJZVr6FSc5VfunxtDiFilc7w', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-19 13:10:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (547, 'INV-20261119-0004', 'gFZrgg12mC1Dpt4ta1VtFfJc1cbj9oCx', 3, 1, NULL, 358, 0, 0.00, 4, 362, 2, '2026-11-19 14:35:00', 430.00, 0.00, 0.00, 430.00, 'online', 'completed');
INSERT INTO public.sales VALUES (548, 'INV-20261119-0005', 'uU3RycPO9u4oKu2NAoq-Ff8f9WDlpwYr', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-19 14:37:00', 860.00, 0.00, 0.00, 860.00, 'card', 'completed');
INSERT INTO public.sales VALUES (549, 'INV-20261119-0006', 'GIO1RRMqVBnrDY32I1zqy1bpp_4NIdS5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-19 14:38:00', 537.00, 0.00, 0.00, 537.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (550, 'INV-20261119-0007', 'oJQtgf9i32GUQ9hErYSa_naTNPn835tw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-19 15:27:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (551, 'INV-20261119-0008', 'dYR0lI-BufjzAkLh1dj8Coc4Sh0lAxBw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-19 15:50:00', 600.00, 0.00, 0.00, 600.00, 'card', 'completed');
INSERT INTO public.sales VALUES (552, 'INV-20261120-0001', 'PkR8dfI281HdYwmfAqaBM7udwqAnu1Cb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 05:03:00', 134.00, 0.00, 0.00, 134.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (553, 'INV-20261120-0002', 'p_PmrTUYxPjvYa-3iO2XRe-FuI8eNsnu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 05:29:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (554, 'INV-20261120-0003', 'vR1cIXMDAjCIL4ask9KSccnN5dGLlHwI', 2, 1, NULL, 356, 0, 0.00, 2, 358, 2, '2026-11-20 06:21:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (555, 'INV-20261120-0004', 'ltBgY-xxOm2vHdVVZFu5Ej6F_DGiTKFg', 2, 1, NULL, 358, 0, 0.00, 1, 359, 2, '2026-11-20 09:41:00', 175.00, 0.00, 0.00, 175.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (556, 'INV-20261120-0005', 'HaRQKQFiZE4yAdzQVnmAfRMdDIBNR8Qm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 10:03:00', 570.00, 0.00, 0.00, 570.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (557, 'INV-20261120-0006', 'gYoW3noCmxBID3RqqBDttfHfEhYrYAC-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 11:07:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (558, 'INV-20261120-0007', 'c5_m0SSfXFNaw5MJ8T7rSRKALZGFBABP', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 11:39:00', 820.00, 0.00, 0.00, 820.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (559, 'INV-20261120-0008', 'k4QpM0WqBlTBhJymhI1Danix-Q5Q5MQi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 13:28:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (560, 'INV-20261120-0009', 'eBUGMeT_-Oa5L0LC3o-dGHBfjCY5POQY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-20 13:34:00', 454.00, 22.70, 0.00, 431.30, 'online', 'completed');
INSERT INTO public.sales VALUES (561, 'INV-20261121-0001', '3SQhNCMTWCsNdN6bIAFhtsIZAhy95CBK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-21 05:07:00', 84.00, 0.00, 0.00, 84.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (562, 'INV-20261121-0002', 'qg6hckntFmW64DPm6CZqmAb9p2zCF4eE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-21 07:56:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (563, 'INV-20261121-0003', '16FDjThblkybZFd2z2WaL7-BeJEy9X7Y', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-21 08:36:00', 390.00, 0.00, 0.00, 390.00, 'online', 'completed');
INSERT INTO public.sales VALUES (564, 'INV-20261121-0004', 'M8zP9i1KoOKvgveFtpsMlNt6m9K5q4JY', 2, 1, NULL, 359, 0, 0.00, 5, 364, 2, '2026-11-21 09:20:00', 510.00, 0.00, 0.00, 510.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (565, 'INV-20261121-0005', 'EYLlgGYF-gu-VPDtE_R9VC_w9IINTRP3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 11:48:00', 446.00, 0.00, 0.00, 446.00, 'card', 'completed');
INSERT INTO public.sales VALUES (566, 'INV-20261121-0006', 'C-rLaD7xtYzPIybgwVdB94-6dGSVrub-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 12:23:00', 358.00, 0.00, 0.00, 358.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (567, 'INV-20261121-0007', 'EqSoVMDSHV2VGPRsg8VwMPg-Y1jOVw9U', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-21 12:34:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (568, 'INV-20261121-0008', 'QyAvFKzGLv3YnB-z13YGNok6l5Mq_0UZ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 12:53:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (569, 'INV-20261122-0001', 'kMcQ6hS0xknhBk-nnB5QPjIxLAhwcWQp', 2, 1, NULL, 364, 0, 0.00, 1, 365, 2, '2026-11-22 06:06:00', 195.00, 0.00, 0.00, 195.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (570, 'INV-20261122-0002', 'zjcjkSrbrO0HqG1d60Gb19upZkZc_raE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 07:03:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (571, 'INV-20261122-0003', 'qNnhVc43_OsqzdhIqow1ee0OlPtK5iz1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 08:55:00', 601.00, 0.00, 0.00, 601.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (572, 'INV-20261122-0004', '_9pex7ne2A3SfM2mjvCtEcLbqw8duIwX', 2, 1, NULL, 365, 0, 0.00, 0, 365, 2, '2026-11-22 09:43:00', 64.00, 0.00, 0.00, 64.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (573, 'INV-20261122-0005', 'Kc3vRUM2SvUom9_AOEi4Tm5ITIb_NvFw', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 11:41:00', 305.00, 0.00, 0.00, 305.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (574, 'INV-20261122-0006', 'LVnFOA4H9-fgt5ohSZXjfhtOZVjUrLHf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 11:45:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (575, 'INV-20261122-0007', 'Q3Mnh6oUZRvmKhk054_sVjKkvGdKRtni', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 12:43:00', 500.00, 0.00, 0.00, 500.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (576, 'INV-20261122-0008', 'ZS87FYFf2oao1TDrPTR-O1fCNo6prX00', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 14:22:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (577, 'INV-20261122-0009', '5mGCNOegr_XZCztt8eGHomz09-WBlHrO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-22 14:37:00', 112.00, 0.00, 0.00, 112.00, 'card', 'completed');
INSERT INTO public.sales VALUES (578, 'INV-20261123-0001', 'l_SDvCIqXaLOXXnHMW1eFu6ho5K3Dz_P', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 05:35:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (579, 'INV-20261123-0002', 'Wb5Ur2ezkY-_FktAQsOk1jKc8Y8Tf2Jm', 2, 1, NULL, 365, 0, 0.00, 4, 369, 1, '2026-11-23 05:51:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (580, 'INV-20261123-0003', 'wXxGrWLkoFeYRRYbVu7J4QgoJYx2FhsK', 2, 1, NULL, 369, 0, 0.00, 0, 369, 2, '2026-11-23 06:01:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (581, 'INV-20261123-0004', '1AIqtvyAUbMgrleV7mPBZpV6AT70GupR', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 06:12:00', 245.00, 0.00, 0.00, 245.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (582, 'INV-20261123-0005', '7bWo324SbndVnzytduGucIDj8fATkFhn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 07:04:00', 880.00, 0.00, 0.00, 880.00, 'card', 'completed');
INSERT INTO public.sales VALUES (583, 'INV-20261123-0006', '5sNSWw30fi758PYPC5lvppLL0pFe3TL0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 09:37:00', 1320.00, 0.00, 0.00, 1320.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (584, 'INV-20261123-0007', '5JvWgMOm8JXfYMNw8DyyzzhSeaiOaDdm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 11:17:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (585, 'INV-20261123-0008', 'R85x2U24raKBX5owPQACAzuvHRvoqvBS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 11:17:00', 207.00, 0.00, 0.00, 207.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (586, 'INV-20261123-0009', 'xGn2x4uBxcVizllZUT8CElZvhW57MBMc', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-23 14:30:00', 39.00, 1.95, 0.00, 37.05, 'online', 'completed');
INSERT INTO public.sales VALUES (587, 'INV-20261124-0001', '7pLzkdADnWW2TcKOiGN_sbzLnoMCFcNu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 05:07:00', 399.00, 0.00, 0.00, 399.00, 'online', 'completed');
INSERT INTO public.sales VALUES (588, 'INV-20261124-0002', 'THaRzMi40XCYHxgXfPhZa6y1EA6pKUB-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 05:34:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (589, 'INV-20261124-0003', 'sh72w4wutpFBkUhoYjoDA80dkX8kqn7G', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 06:26:00', 542.00, 0.00, 0.00, 542.00, 'card', 'completed');
INSERT INTO public.sales VALUES (590, 'INV-20261124-0004', 'TpbwbEtQwyCvCDqQLDKQqTd-5KXe_o_j', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 07:14:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (591, 'INV-20261124-0005', 'qe410hGEly0idMDzeWLwnsuqGc2xwneO', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 07:33:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (592, 'INV-20261124-0006', 'jeTn_ZrBcjYR5S4zCkqmUEH3fnKTFjGz', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 09:15:00', 80.00, 0.00, 0.00, 80.00, 'card', 'completed');
INSERT INTO public.sales VALUES (593, 'INV-20261124-0007', 'DHI1bXYTS62jzS3Ds6IJjRII0-SyJpgn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 12:28:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (594, 'INV-20261124-0008', 'mxjaVrZ0NAocfJ6jBrjAFH_rfYszGrN4', 2, 1, NULL, 369, 0, 0.00, 2, 371, 2, '2026-11-24 12:53:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (595, 'INV-20261124-0009', '-BsElCiwvlqMYcWq9aOeV6TDzAhxaDFj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 12:57:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (596, 'INV-20261124-0010', 'Zan3Z-0VZx-Xdl8c-gTNsHTXcIRchL3N', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-24 14:41:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (597, 'INV-20261125-0001', 'P7mTY_QDHfDTUAJCgmA5Z75Eyb4TtwPk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 04:51:00', 502.00, 0.00, 0.00, 502.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (598, 'INV-20261125-0002', 'v_IqRTwdd37QQ3svWXlbQUWy9eOcSaUM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-25 04:55:00', 655.00, 0.00, 0.00, 655.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (599, 'INV-20261125-0003', 'Klf5vmFtI-ESBHqTHfv4K9mDIzDl9hjS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-25 06:32:00', 102.00, 5.10, 0.00, 96.90, 'cash', 'completed');
INSERT INTO public.sales VALUES (600, 'INV-20261125-0004', 'rhm9T5m_acpZcqh-x-LtWwdDpoxPRoNg', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-25 07:31:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (601, 'INV-20261125-0005', 'XK_I28Y1KimF3vZ9jP7DDQfAqOJqvVr7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-25 13:47:00', 750.00, 0.00, 0.00, 750.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (602, 'INV-20261125-0006', 'z3FHpQvoiZuB2dB6-ZGlg71ERCw_QtyJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-25 14:31:00', 1435.00, 0.00, 0.00, 1435.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (603, 'INV-20261126-0001', 'ZrUjSQ18ERLM_eAKU1WuMUO2ZRglKKBD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 09:09:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (604, 'INV-20261126-0002', 'r54n25-WgqTALpXST_jJApBzBjnfhz5q', 2, 1, NULL, 371, 0, 0.00, 6, 377, 2, '2026-11-26 09:35:00', 615.00, 0.00, 0.00, 615.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (605, 'INV-20261126-0003', 'BK93tAQK1g96JcOkyoNpcVnV4LKH_udt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 11:25:00', 612.00, 0.00, 0.00, 612.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (606, 'INV-20261126-0004', 'hY2_LkWCfUGd5FP-WF-mE0Hanz-otNDt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 11:35:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (607, 'INV-20261126-0005', 'zY4b3ZdihmqM0zPb7W0PvmXBjpqO12dD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 11:52:00', 444.00, 0.00, 0.00, 444.00, 'card', 'completed');
INSERT INTO public.sales VALUES (608, 'INV-20261126-0006', 'mhVHDlLLd1bIyjxWaziMudE78OOllC6l', 3, 1, NULL, 362, 0, 0.00, 6, 368, 2, '2026-11-26 12:40:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (609, 'INV-20261126-0007', 'yYRKhS-zdYBb5zrBV-PzijvT5_vI6wvB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 13:21:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (610, 'INV-20261126-0008', '6eSwG9DvLWgcXNhBpxkOT2udklPJpc5y', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-26 13:47:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (611, 'INV-20261127-0001', '5ZS16VbACm4lrQ1pXmoxRQrAU74yRF2s', 3, 1, NULL, 368, 0, 0.00, 0, 368, 2, '2026-11-27 05:26:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (612, 'INV-20261127-0002', 'TbVP2lLtL9s1LXvgQ6ZKtxtCV14wZUGm', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 06:27:00', 390.00, 0.00, 0.00, 390.00, 'card', 'completed');
INSERT INTO public.sales VALUES (613, 'INV-20261127-0003', 'IVeGElpd6Zl_zj7qs-_66USuOcrfcLvA', 3, 1, NULL, 368, 0, 0.00, 4, 372, 2, '2026-11-27 07:12:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (614, 'INV-20261127-0004', '-Z7ROIfMIRB440XdGhckcWACpSDcbxug', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 08:00:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (615, 'INV-20261127-0005', 'oHWxAj4lFUmniKAkqWFD-j0qE3Qm21zU', 2, 1, NULL, 377, 0, 0.00, 1, 378, 1, '2026-11-27 08:55:00', 112.00, 0.00, 0.00, 112.00, 'online', 'completed');
INSERT INTO public.sales VALUES (616, 'INV-20261127-0006', 'nFX6gmfSPAlzizD-wodi_lJQjHjCX6Hj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 10:03:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (617, 'INV-20261127-0007', 'XHtD42jAvVo5YT59Rryk3s9JTMdNT1we', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 10:55:00', 850.00, 0.00, 0.00, 850.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (618, 'INV-20261127-0008', 'w0nvPZeNQn6nw5VDGPSPX5tI12bDivAi', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 14:38:00', 214.00, 0.00, 0.00, 214.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (619, 'INV-20261127-0009', 'zvSLmMW17yFJjkA9CJfFUpIlBw5Q08Av', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-27 16:00:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (620, 'INV-20261128-0001', 'CdVbovEck_x7IHeBVazX6p3ackCNAvhb', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-28 05:24:00', 318.00, 0.00, 0.00, 318.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (621, 'INV-20261128-0002', 'Hgzumm3VLCNwXCpr96QfTn7lX9yEMiBh', 3, 1, NULL, 372, 0, 0.00, 2, 374, 2, '2026-11-28 11:11:00', 225.00, 0.00, 0.00, 225.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (622, 'INV-20261128-0003', 'EoEaiHp46t0OOjIbPr_fUPZHHDnJETH5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-28 13:07:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (623, 'INV-20261128-0004', '0W2D5_bFRTlxDZ-5V5U7mkH2JefPBgVo', 2, 1, NULL, 378, 0, 0.00, 4, 382, 2, '2026-11-28 13:37:00', 465.00, 0.00, 0.00, 465.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (624, 'INV-20261128-0005', 'SzeNX4krFNIK933vXRJoIrG9oHEvM_o0', 2, 1, NULL, 382, 0, 0.00, 0, 382, 2, '2026-11-28 14:05:00', 84.00, 0.00, 0.00, 84.00, 'card', 'completed');
INSERT INTO public.sales VALUES (625, 'INV-20261128-0006', 'LSNqwdA9f0M5VSfUZ2qbaHCpuwsJ5PdB', 3, 1, NULL, 374, 0, 0.00, 2, 376, 2, '2026-11-28 14:30:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (626, 'INV-20261128-0007', 'Yu70eRefrJcOwv0t7bkp7SP8Nlu5_59F', 3, 1, NULL, 376, 0, 0.00, 2, 378, 1, '2026-11-28 15:12:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (627, 'INV-20261129-0001', 'XoWNkFQHG4qG0gWAhrG-gNGnBTbMauiA', 3, 1, NULL, 378, 0, 0.00, 5, 383, 2, '2026-11-29 04:12:00', 584.00, 0.00, 0.00, 584.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (628, 'INV-20261129-0002', 'hAi7CccoPEGRgwtQBd03CC4BaoD178m-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-29 04:24:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (629, 'INV-20261129-0003', '1bAU_ih5xqsIc9o59XfbmsGt6apwv5W-', 2, 1, NULL, 382, 0, 0.00, 6, 388, 2, '2026-11-29 05:39:00', 650.00, 0.00, 0.00, 650.00, 'online', 'completed');
INSERT INTO public.sales VALUES (630, 'INV-20261129-0004', 'oAgMLgocvmxt9vW-MDymgYiGJFlDA_Mq', 3, 1, NULL, 383, 0, 0.00, 6, 389, 2, '2026-11-29 09:43:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (631, 'INV-20261129-0005', 'U3QvaWFN9MSlK9yyaot0uRk70A4Kc5zY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-29 10:28:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (632, 'INV-20261129-0006', '3K6LfhQw_GP_CZjM6_VVKHBvCSNA79Sm', 2, 1, NULL, 388, 0, 0.00, 4, 392, 2, '2026-11-29 11:52:00', 406.00, 0.00, 0.00, 406.00, 'card', 'completed');
INSERT INTO public.sales VALUES (633, 'INV-20261129-0007', '5BA_7B3wPyPzvlUj6B-hY560ZykkXyZK', 2, 1, NULL, 392, 0, 0.00, 2, 394, 2, '2026-11-29 12:52:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (634, 'INV-20261129-0008', 'b0hUANSTP9h14M6ONgc8KzoCAIPzh0Rh', 2, 1, NULL, 394, 0, 0.00, 2, 396, 1, '2026-11-29 14:13:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (635, 'INV-20261129-0009', 'rcxQEf8fhaauUInq6X1D7ODXNKa9lVNJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 15:28:00', 54.00, 2.70, 0.00, 51.30, 'cash', 'completed');
INSERT INTO public.sales VALUES (636, 'INV-20261129-0010', 'tBnB5cDPYy2v82HWR3kCabg-ldeeaPoY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-29 15:41:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (637, 'INV-20261130-0001', 'VZnyKzxNHOT_ggb0TAuhw9P3yReWQUJU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-30 05:11:00', 622.00, 0.00, 0.00, 622.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (638, 'INV-20261130-0002', 'winTSUtQUnuxJNd_YCbUW0MHyIRuxzgK', 3, 1, NULL, 389, 0, 0.00, 6, 395, 2, '2026-11-30 05:51:00', 695.00, 0.00, 0.00, 695.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (639, 'INV-20261130-0003', 'kkLSgyDZjYVGma3KDASs_qnX-AmATXj1', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-30 06:04:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (640, 'INV-20261130-0004', 'vkjuuuznHuK8bPpjlDPW542UrDvXWdkW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 11:32:00', 420.00, 21.00, 0.00, 399.00, 'card', 'completed');
INSERT INTO public.sales VALUES (641, 'INV-20261130-0005', 'ww1FuFRIwWKaVxM6Q9Flre449eOK1XNT', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-30 11:36:00', 453.00, 0.00, 0.00, 453.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (642, 'INV-20261130-0006', 'D3xsvZOnXta9zD0TweuZue0Bqv8BhUzZ', 3, 1, NULL, 395, 0, 0.00, 0, 395, 2, '2026-11-30 12:47:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (643, 'INV-20261130-0007', 'qYR0P-Ui--sMUVWcQeO2cVelzY9ks4Pf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-30 13:13:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (644, 'INV-20261130-0008', 'g_AqWUCRCYZ2vbU6AEr8HDu8-fCxamKB', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-11-30 15:20:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (645, 'INV-20261201-0001', 'O1Ei_Mve1FQn-0r195PBlvG201vxOjTn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 04:14:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (646, 'INV-20261201-0002', '2cVrtIuJlNCgfpsI5Nqy7X4gXx7XJ7Mf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 04:16:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (647, 'INV-20261201-0003', 'UtYYavT2TQCZc2AObKbJzXDS1NNO0GCs', 3, 1, NULL, 395, 0, 0.00, 2, 397, 1, '2026-12-01 05:56:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (648, 'INV-20261201-0004', 'Z_EahGuQIJFL-wLfx_luy3mTreGCed4B', 2, 1, NULL, 396, 0, 0.00, 6, 402, 2, '2026-12-01 06:01:00', 620.00, 0.00, 0.00, 620.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (649, 'INV-20261201-0005', 'wa51L4HNJUB49WPhSR-v4s-RU2KEMY1g', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 06:03:00', 151.00, 0.00, 0.00, 151.00, 'online', 'completed');
INSERT INTO public.sales VALUES (650, 'INV-20261201-0006', 'bCcsAbg6Dw5qkhsO5JQLEqPsB7T9zz_C', 3, 1, NULL, 397, 0, 0.00, 2, 399, 2, '2026-12-01 11:16:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (651, 'INV-20261201-0007', 'MQEGrDHGNZPjFglSFzysfGpdwdMzDydC', 3, 1, NULL, 399, 0, 0.00, 8, 407, 2, '2026-12-01 11:47:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (652, 'INV-20261201-0008', 'ixeINvrKUYn9C9axi8Rl9MlBImDZ7hiu', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 12:02:00', 63.00, 3.15, 0.00, 59.85, 'online', 'completed');
INSERT INTO public.sales VALUES (653, 'INV-20261201-0009', 'UPBHq8q1lxMn01ltTEg5acuzJSus_sUo', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 13:13:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (654, 'INV-20261201-0010', 'lxrvurKurMJh7PObwx4TMMJE9qcpdW_n', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-01 13:53:00', 650.00, 32.50, 0.00, 617.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (655, 'INV-20261202-0001', 'S6XgLi9pA7HdbI_buieIEaFoY2mdvvey', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 04:44:00', 214.00, 0.00, 0.00, 214.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (656, 'INV-20261202-0002', '7jR_QJwdMOd7jIhZm2uzi_5X8eBy70C3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 04:55:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (657, 'INV-20261202-0003', 'TgPxsbtgvnODD-pTykTjawWN3aWZ8v6L', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 09:56:00', 750.00, 0.00, 0.00, 750.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (658, 'INV-20261202-0004', 'W5rfYG_jVFdal0NjjADHeRzncMpeJ52k', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 12:16:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (659, 'INV-20261202-0005', '1r3mA99nX05Cf42qfRgzQf4F9Hpk-Lqk', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 12:55:00', 340.00, 0.00, 0.00, 340.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (660, 'INV-20261202-0006', 's8A3Xq3IAnvwLmfAyFsVAfocgaSXVaRU', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 14:10:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (661, 'INV-20261202-0007', 'xd5gXnVtE4Zop3ZsTXGFG9sD53UEARVl', 3, 1, NULL, 407, 0, 0.00, 0, 407, 2, '2026-12-02 14:33:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (662, 'INV-20261202-0008', 'MoXqIFeBrNW360tTWeGbVVsYmD2BHSVD', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 14:41:00', 1530.00, 0.00, 0.00, 1530.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (663, 'INV-20261202-0009', '1GOiBuD8s4pWfEVwEdyupDxfUDHI7KDt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-02 15:41:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (664, 'INV-20261203-0001', '5gxEGqbksQornCql93Huj_v4qcmgymrN', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-03 06:19:00', 525.00, 0.00, 0.00, 525.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (665, 'INV-20261203-0002', 'koZLyy0zyPhrVTfq-QnP34Uz36fgwO3o', 3, 1, NULL, 407, 0, 0.00, 7, 414, 1, '2026-12-03 07:41:00', 709.00, 0.00, 0.00, 709.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (666, 'INV-20261203-0003', '3doffQoPEqAF8aU17bstqHQi8Iiw1u2Z', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-03 07:45:00', 127.00, 0.00, 0.00, 127.00, 'card', 'completed');
INSERT INTO public.sales VALUES (667, 'INV-20261203-0004', 'f8rivIEWq1J0XpINTov4VXlE-ol51ji5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-03 08:12:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (668, 'INV-20261203-0005', 'zQMOZyFKW0EQDrIADRqsEWKkmBzYrOJt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-03 12:36:00', 762.00, 0.00, 0.00, 762.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (669, 'INV-20261203-0006', 'S4OPOxKddXAS-jOVVecnmq3kfznMqMe0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-03 13:47:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (670, 'INV-20261203-0007', 'Wxe-Ol99aSSrVn8EDdmF2BiBeoM0gELP', 3, 1, NULL, 414, 0, 0.00, 6, 420, 2, '2026-12-03 13:51:00', 650.00, 0.00, 0.00, 650.00, 'online', 'completed');
INSERT INTO public.sales VALUES (671, 'INV-20261204-0001', '9pNljpzLD9jfpN0VknuBUTVvSHVx6yhh', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 04:52:00', 204.00, 0.00, 0.00, 204.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (672, 'INV-20261204-0002', '-kRDFOgz_sBH3f5uOqVDSmWJzdwo1709', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 05:04:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (673, 'INV-20261204-0003', '6nMgduGkMHE4d2VyaJhLQf73EBbpyqts', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 06:21:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (674, 'INV-20261204-0004', 'o0cArOpp-ZAnnmFVvc5Do2SNCLC3ZygJ', 2, 1, NULL, 402, 0, 0.00, 2, 404, 2, '2026-12-04 06:59:00', 278.00, 0.00, 0.00, 278.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (675, 'INV-20261204-0005', 'hPradnyNkVtN0jM2CtwqcP7Kw7Rh33Yj', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 07:12:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (676, 'INV-20261204-0006', 'NoDG7Fcw1zEFmATr51ncFHzfwgB7MYe4', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 07:50:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (677, 'INV-20261204-0007', '8oD_gD2a_O5eCCLJRjV4WPF6M07DprRG', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 08:55:00', 112.00, 0.00, 0.00, 112.00, 'online', 'completed');
INSERT INTO public.sales VALUES (678, 'INV-20261204-0008', '3HrO-HJLmLIQlf6oT_oxgNKfHfAmG_fQ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 09:03:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (679, 'INV-20261204-0009', 'fuud3pCfX5QYRoV3v8JQMrUYN_kCyH7m', 2, 1, NULL, 404, 0, 0.00, 6, 410, 2, '2026-12-04 12:01:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (680, 'INV-20261204-0010', 'KuTHOmLV3asQpU0fAMSA_Qopnl0Sw-MI', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-04 12:28:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (681, 'INV-20261204-0011', 'dX-XRnv3j8Jw7SE1Z4HyeA4n0miou9ps', 2, 1, NULL, 410, 0, 0.00, 39, 449, 2, '2026-12-04 14:35:00', 3920.00, 0.00, 0.00, 3920.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (682, 'INV-20261204-0012', '9RS05HtxPK-0j1JbQBEIjFg9kg4qSTej', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 15:41:00', 80.00, 0.00, 0.00, 80.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (683, 'INV-20261205-0001', 'Y4obmz6vF3MKMLTNcCl102ii3762OhOV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-05 06:04:00', 263.00, 0.00, 0.00, 263.00, 'online', 'completed');
INSERT INTO public.sales VALUES (684, 'INV-20261205-0002', 'jAnHBU5MoVQKorIbqNKL511bFt7taJe2', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-05 06:45:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (685, 'INV-20261205-0003', 'cTayFPArlzk0E-ReQahFXriDeX-KLqMF', 3, 1, NULL, 420, 0, 0.00, 2, 422, 2, '2026-12-05 07:06:00', 221.00, 0.00, 0.00, 221.00, 'online', 'completed');
INSERT INTO public.sales VALUES (686, 'INV-20261205-0004', 'mmMhR32cWUoFx4P1e1NJ6kVP2SQR-R05', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 08:26:00', 574.00, 0.00, 0.00, 574.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (687, 'INV-20261205-0005', 'voJ9ldbLeti6c0uQM-lP-E1Z9NjBWl0-', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-05 08:51:00', 149.00, 0.00, 0.00, 149.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (688, 'INV-20261205-0006', 'x3pLogaPwaK8Nxq6kdpuGNW2TFUrkn4v', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-05 09:52:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (689, 'INV-20261205-0007', 'EBqIjiPU4kJDAI2toat5FTSgcCfgo3Gc', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 12:15:00', 840.00, 0.00, 0.00, 840.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (690, 'INV-20261206-0001', '8rPop-S0ERWOgCjVxdWtsF4c_tHs04zt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 06:22:00', 26.00, 0.00, 0.00, 26.00, 'card', 'completed');
INSERT INTO public.sales VALUES (691, 'INV-20261206-0002', 'JqBpXlJHWI74gdkg1lI0ATa21ugs_Y23', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 07:20:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (692, 'INV-20261206-0003', 'kj6pmMQ1YYGCsfSlkIx7RuJfb51_o2KY', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 07:40:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (693, 'INV-20261206-0004', 'XITnD9f0aFpdnMwaEdZjdwZV_wzpkKoC', 2, 1, NULL, 449, 0, 0.00, 3, 452, 2, '2026-12-06 08:55:00', 369.00, 0.00, 0.00, 369.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (694, 'INV-20261206-0005', 'qM0E_EzkEhQxDRvZDFRC6tQs4HeFp2Ti', 2, 1, NULL, 452, 0, 0.00, 0, 452, 2, '2026-12-06 09:34:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (695, 'INV-20261206-0006', 'taj5dqxja4acmKzvqaqETv23m336pIkf', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 10:21:00', 648.00, 0.00, 0.00, 648.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (696, 'INV-20261206-0007', 'H7o1AHQiOPEZqz1Lfg9Bd6xc6bNeg2pW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 12:44:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (697, 'INV-20261206-0008', 'uaUkveRuv2IVjOE34xA-fS-_f2Zh3mOM', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-06 15:22:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (698, 'INV-20261207-0001', 'Z7sLfTTgG_mcG0msCDRkz5ysbzs_uMUs', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 04:29:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (699, 'INV-20261207-0002', 'YFFaop7k4sW4uScY0IbadgyQFAqTh48U', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-07 04:49:00', 525.00, 0.00, 0.00, 525.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (700, 'INV-20261207-0003', 'avS8kQOFM9k-bmC5t6w6dbCDQR5RKagz', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 06:07:00', 1185.00, 0.00, 0.00, 1185.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (701, 'INV-20261207-0004', 'F_HApR8GAL23ZdiKswvODtkaoi3fOsui', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 06:46:00', 762.00, 0.00, 0.00, 762.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (702, 'INV-20261207-0005', '57BBSV2XRRvTHsgQPu6Qf-N9RfLtAgah', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 10:05:00', 80.00, 0.00, 0.00, 80.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (703, 'INV-20261207-0006', 'z1N0yZvu8ZjN--Ht4pYG9FDzRtngEnAS', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 13:55:00', 355.00, 0.00, 0.00, 355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (704, 'INV-20261207-0007', '2Ml8fL3JJNl8xTm3ITSMUcnnGROW5xWA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 14:43:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (705, 'INV-20261207-0008', 'PjYURry2u683f6RVOzEVdfY2BU54wqM_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-07 15:50:00', 639.00, 0.00, 0.00, 639.00, 'card', 'completed');
INSERT INTO public.sales VALUES (706, 'INV-20261208-0001', '8otAIYZ94WTJnPgloCu88sSZg70N2oZ3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 05:38:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (707, 'INV-20261208-0002', 'XK0YC4gb_5ivyUr4IWrApG8PouuB__-O', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 06:56:00', 228.00, 0.00, 0.00, 228.00, 'card', 'completed');
INSERT INTO public.sales VALUES (708, 'INV-20261208-0003', 'rGlbpOV38DzfzVk6EkSU69FipklWJy3j', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 09:56:00', 440.00, 0.00, 0.00, 440.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (709, 'INV-20261208-0004', 'Q9v1-GV36_excDWtJupcyftQ0sD9XQoV', 3, 1, NULL, 422, 0, 0.00, 2, 424, 1, '2026-12-08 11:15:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (710, 'INV-20261208-0005', 'uT9ApDpF4EtBZuQei4fmDxjLr6MId5ps', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 11:21:00', 709.00, 35.45, 0.00, 673.55, 'cash', 'completed');
INSERT INTO public.sales VALUES (711, 'INV-20261208-0006', 'RMp28Xo6pzkmQISm2RNL3qYv174XUu5V', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 12:00:00', 80.00, 4.00, 0.00, 76.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (712, 'INV-20261208-0007', 'nJxZq3tr4KbRkgNt_jkEjOW28V-Mybda', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 12:37:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (713, 'INV-20261208-0008', '0EsMdqvp4ZUM5SiB6YSIbVxhOogN5mxs', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 13:53:00', 780.00, 0.00, 0.00, 780.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (714, 'INV-20261208-0009', 'oP8OckWIt8DaGmZ6U30jy0NLhY5ZeZU5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 15:26:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (715, 'INV-20261208-0010', '_qdP0i7TJA39G3D4elS0kokAhAEDi1Hv', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-08 15:50:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (716, 'INV-20261209-0001', 'aS0TSDB_56-GUg3zXooNCDNEpcIqrn1_', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-09 05:58:00', 257.00, 0.00, 0.00, 257.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (717, 'INV-20261209-0002', 'kNtb4l8BFKuE6z4i3cq5iCjVqs-aVeEW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-09 07:51:00', 829.00, 0.00, 0.00, 829.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (718, 'INV-20261209-0003', 'dudfX_QSW_WjpeL-_R5zBVdpZIZXW0e7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 10:09:00', 372.00, 0.00, 0.00, 372.00, 'card', 'completed');
INSERT INTO public.sales VALUES (719, 'INV-20261209-0004', '-Qb0bodig65Da3wYFVVboWhXBMD7V5GF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-09 12:07:00', 480.00, 0.00, 0.00, 480.00, 'online', 'completed');
INSERT INTO public.sales VALUES (720, 'INV-20261209-0005', 'J_GHgah4jVJ7gOGajpkwgwX2kIy2--S5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-09 15:28:00', 1590.00, 0.00, 0.00, 1590.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (721, 'INV-20261210-0001', 'cY3cOQeqOKRnXlgocR0u7VEyxfVy3XsP', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 04:32:00', 112.00, 0.00, 0.00, 112.00, 'online', 'completed');
INSERT INTO public.sales VALUES (722, 'INV-20261210-0002', 'kXizxoPbjIMHIhfAF14xzM0xLvIjwv5u', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 04:54:00', 63.00, 0.00, 0.00, 63.00, 'card', 'completed');
INSERT INTO public.sales VALUES (723, 'INV-20261210-0003', 'JP3H7sJqkVMiuCdfwm4vqUOJ7diVPv2n', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 06:48:00', 245.00, 0.00, 0.00, 245.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (724, 'INV-20261210-0004', '973-Y2s13ahrfgdGjTVRxT0aHOWs4m9V', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 08:16:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (725, 'INV-20261210-0005', 'vWbUTjN94TwDSFdfRtqWYQbEtJdfy55h', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 11:33:00', 700.00, 0.00, 0.00, 700.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (726, 'INV-20261210-0006', 'KzDBKPO1gmM-72se_qFjX-PIYI_sisLW', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 14:19:00', 649.00, 0.00, 0.00, 649.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (727, 'INV-20261210-0007', 'QJqHclXQSTVW3BBftXykuYcU3sXNaskL', 3, 1, NULL, 424, 0, 0.00, 6, 430, 2, '2026-12-10 15:16:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (728, 'INV-20261210-0008', 'hwE9p-qqvj54YLdWlQUk_qxMfIWVk2rT', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-10 15:17:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (729, 'INV-20261211-0001', 'qZSzvfyhiQreLcwUeIk4piiOQANiDbYe', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 07:51:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (730, 'INV-20261211-0002', 'zBVAh74QOsmKPIfclugWs_Ivt1VzhVj7', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 09:12:00', 480.00, 24.00, 0.00, 456.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (731, 'INV-20261211-0003', 'fzbENjHfICECW8x7ERYe0BKl8E5zHATQ', 3, 1, NULL, 430, 0, 0.00, 8, 438, 2, '2026-12-11 09:30:00', 845.00, 0.00, 0.00, 845.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (732, 'INV-20261211-0004', 'YulgFvKHCfAAhCS7ppeB3SXirzHto-y5', 3, 1, NULL, 438, 0, 0.00, 0, 438, 2, '2026-12-11 09:44:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (733, 'INV-20261211-0005', 'OYAhEyj-BhFTvFMLlkDjEp3owhc8drkP', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 10:12:00', 440.00, 0.00, 0.00, 440.00, 'online', 'completed');
INSERT INTO public.sales VALUES (734, 'INV-20261211-0006', 'e8xoR-cro9NkvjH12jGlCeSLLPd9-g4C', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 13:08:00', 95.00, 4.75, 0.00, 90.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (735, 'INV-20261211-0007', 'JegpXb9xmssNblDbKlxcYG_VLxk624-0', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 15:13:00', 464.00, 0.00, 0.00, 464.00, 'card', 'completed');
INSERT INTO public.sales VALUES (736, 'INV-20261211-0008', 'KHjx9Jykrs6FWtTgoTYLySyt7_8hOo14', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 15:17:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (737, 'INV-20261211-0009', 'RX7MlPtZanHxU8hbyDDbPS35JcXp9Xpt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-11 15:52:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (738, 'INV-20261212-0001', 'LSzJoaC6k-1JODJKxatvWktP1ldxyC-N', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 06:43:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (739, 'INV-20261212-0002', 'I91YNsJvFZ6R9-wNBFK1UI0Jhd2gcrYo', 2, 1, NULL, 452, 0, 0.00, 2, 454, 2, '2026-12-12 08:01:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (740, 'INV-20261212-0003', '9BJUTaq-iTMNddDO7VKJvT_ndJxojsFw', 3, 1, NULL, 438, 0, 0.00, 1, 439, 2, '2026-12-12 09:21:00', 130.00, 0.00, 0.00, 130.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (741, 'INV-20261212-0004', 'KQc6JBMyXBJt-y7k9mrICAxBI-XiFR9c', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 10:55:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (742, 'INV-20261212-0005', 'o6L78gnYKReptRhVBR8HUJF52nugTAve', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 11:02:00', 64.00, 0.00, 0.00, 64.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (743, 'INV-20261212-0006', '10A_usQ7nINqbcrhjd8xd-aKc4RoPuGb', 3, 1, NULL, 439, 0, 0.00, 2, 441, 1, '2026-12-12 11:25:00', 204.00, 0.00, 0.00, 204.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (744, 'INV-20261212-0007', 'N6BJW9VxgMlcHvubwky4JjYyN-711i8D', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 11:55:00', 485.00, 0.00, 0.00, 485.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (745, 'INV-20261212-0008', 'KeA4IC8VSFzYSf8Bi5M8F8CFDWxYmkjt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 12:28:00', 54.00, 0.00, 0.00, 54.00, 'card', 'completed');
INSERT INTO public.sales VALUES (746, 'INV-20261212-0009', 'BYNIZG_KDn-lN2P51d2H10yLPALR-WZn', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 12:54:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (747, 'INV-20261212-0010', 'OJLCU3GpFm5ZocfKiWymM5sQLxI14DB3', 2, 1, NULL, 454, 0, 0.00, 0, 454, 1, '2026-12-12 14:59:00', 84.00, 0.00, 0.00, 84.00, 'card', 'completed');
INSERT INTO public.sales VALUES (748, 'INV-20261212-0011', 'BrFEt0uW0xPxKEF90EBaN5lEm5Lnxts8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-12 15:27:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (749, 'INV-20261213-0001', '9dGTQVviGFp_vsGljoH8CC1Hl-5IbhdM', 3, 1, NULL, 441, 0, 0.00, 3, 444, 2, '2026-12-13 05:32:00', 324.00, 0.00, 0.00, 324.00, 'online', 'completed');
INSERT INTO public.sales VALUES (750, 'INV-20261213-0002', 'I5YD-yv5wQk_P8Hn21ihnXQycIpdOa6B', 3, 1, NULL, 444, 0, 0.00, 3, 447, 2, '2026-12-13 08:40:00', 390.00, 0.00, 0.00, 390.00, 'card', 'completed');
INSERT INTO public.sales VALUES (751, 'INV-20261213-0003', 'BcHxbKXIhOzUZNxdLkjB2e7fP50dEr8P', 3, 1, NULL, 447, 0, 0.00, 7, 454, 2, '2026-12-13 09:40:00', 715.00, 0.00, 0.00, 715.00, 'card', 'completed');
INSERT INTO public.sales VALUES (752, 'INV-20261213-0004', 'x5BFuWz1fyD_6gsXMBdqrZ7adQWfXreq', 3, 1, NULL, 454, 0, 0.00, 3, 457, 2, '2026-12-13 11:29:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (753, 'INV-20261213-0005', 'h9tgUjyUZONqRxSLbIP0hU7ZqcQFH5WE', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-13 11:33:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (754, 'INV-20261213-0006', 'qHU_unLlK56JRa8IKTx7i7Z3B6Bc3vR8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-13 12:38:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (755, 'INV-20261213-0007', 'INToooJtz_9vzgm_51ILcvVtg-Lfam__', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-13 14:54:00', 166.00, 0.00, 0.00, 166.00, 'online', 'completed');
INSERT INTO public.sales VALUES (756, 'INV-20261213-0008', 'lRzyKXiSWuj42sxt19ew6SMooc0Z3z1s', 2, 1, NULL, 454, 0, 0.00, 0, 454, 2, '2026-12-13 15:47:00', 26.00, 0.00, 0.00, 26.00, 'online', 'completed');
INSERT INTO public.sales VALUES (757, 'INV-20261214-0001', 'xVRG7ZEr7aaICLaaPkXoxWaq-AkOGzwA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 04:14:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (758, 'INV-20261214-0002', 'nfX5vB68e_1oTRIfaYabbnHiR1UcTPsx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 04:21:00', 63.00, 0.00, 0.00, 63.00, 'online', 'completed');
INSERT INTO public.sales VALUES (759, 'INV-20261214-0003', 'e510XC3Dh9W-FmcFuuibIMQLkKcnC4KJ', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 06:01:00', 597.00, 0.00, 0.00, 597.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (760, 'INV-20261214-0004', 'YR25rvkEA1Px5PXN20USdJtv6CnbG2OA', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 07:23:00', 1005.00, 0.00, 0.00, 1005.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (761, 'INV-20261214-0005', 'JMh582mdvSzvRJ4qjEmmttRNLTiTrwA8', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 08:49:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (762, 'INV-20261214-0006', '8OEkV0gG8VjogGPV8-Xc13jemAmdAr1X', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 08:54:00', 510.00, 0.00, 0.00, 510.00, 'card', 'completed');
INSERT INTO public.sales VALUES (763, 'INV-20261214-0007', 'C7pjyN_tPvRoCi51G66JPJsmnWgXK9kc', 2, 1, NULL, 454, 0, 0.00, 2, 456, 1, '2026-12-14 11:53:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (764, 'INV-20261214-0008', 'LMbN81CO9wCXi69YoDwZrV72BcoFr8n5', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-14 14:14:00', 3919.00, 0.00, 0.00, 3919.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (765, 'INV-20261215-0001', 'VOrvUdii4XYoF75BxToZv2PoXiEvAuvZ', 2, 1, NULL, 456, 0, 0.00, 3, 459, 2, '2026-12-15 06:15:00', 375.00, 0.00, 0.00, 375.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (766, 'INV-20261215-0002', 'TCqANVDJDb2kB18-_ha7c4hoF4R0kiJL', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-15 06:32:00', 39.00, 1.95, 0.00, 37.05, 'cash', 'completed');
INSERT INTO public.sales VALUES (767, 'INV-20261215-0003', '6x8-VS1QeOi8Ukdn97wBTL2xte4Y522r', 2, 1, NULL, 459, 0, 0.00, 9, 468, 2, '2026-12-15 09:09:00', 965.00, 0.00, 0.00, 965.00, 'online', 'completed');
INSERT INTO public.sales VALUES (768, 'INV-20261215-0004', 'CfB-MONCi3NN_HNnCe8z7Y3I-Q9pesFR', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-15 09:20:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (769, 'INV-20261215-0005', 'OLCRg9H88BB5SOeIl8Y01UxLCQzFjCs3', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-15 10:09:00', 515.00, 0.00, 0.00, 515.00, 'online', 'completed');
INSERT INTO public.sales VALUES (770, 'INV-20261215-0006', 'P15OXvkt2Dvhy9LVNmyO1bql6w3ofris', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-15 12:49:00', 303.00, 0.00, 0.00, 303.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (771, 'INV-20261215-0007', 'WtTuZQysqCOUAGUK0vg3IqRWL3qt6_8E', 2, 1, NULL, 468, 0, 0.00, 4, 472, 2, '2026-12-15 13:29:00', 480.00, 0.00, 0.00, 480.00, 'card', 'completed');
INSERT INTO public.sales VALUES (772, 'INV-20261215-0008', '4ZnxDy4caT1OvEzyRamM1H-EzhksIvMx', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-15 13:54:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (773, 'INV-20261216-0001', 'XeoZl0dONeJS-ZFPDAK0orktdb1XBxuR', 2, 1, NULL, 472, 0, 0.00, 3, 475, 2, '2026-12-16 04:26:00', 355.00, 0.00, 0.00, 355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (774, 'INV-20261216-0002', 'l68USqKrVoY-uRRZzzhlrVjGbZVoEM8j', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 05:12:00', 63.00, 0.00, 0.00, 63.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (775, 'INV-20261216-0003', 'dQO_PdnbKmM0WDDYhVKV513nUfNuVIkS', 3, 1, NULL, 457, 0, 0.00, 3, 460, 2, '2026-12-16 06:03:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (776, 'INV-20261216-0004', 'tkCnV79i-zZEly2FXwzipTY6fd_PydiK', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 06:46:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (777, 'INV-20261216-0005', 'kCDgtc_hz9Q6zCZoEmKg0TOwQtXbi84d', 3, 1, NULL, 460, 0, 0.00, 1, 461, 2, '2026-12-16 07:36:00', 130.00, 0.00, 0.00, 130.00, 'card', 'completed');
INSERT INTO public.sales VALUES (778, 'INV-20261216-0006', 'Z5xY2717CvEeEtJG-6RG7HzCpnf_6JQo', 3, 1, NULL, 461, 0, 0.00, 34, 495, 1, '2026-12-16 08:05:00', 3400.00, 0.00, 0.00, 3400.00, 'online', 'completed');
INSERT INTO public.sales VALUES (779, 'INV-20261216-0007', 'm4AB4yXZjYuxOmF-VUdra0Lr7nue2syt', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 09:31:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (780, 'INV-20261216-0008', 'T11iBmrSLuABpb1p2aYL2gCMzUTefcDV', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-16 11:44:00', 789.00, 0.00, 0.00, 789.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (781, 'INV-20261216-0009', 'Y2yanvfDdDntnmpwiRkod6b2IckFfREF', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 12:21:00', 330.00, 0.00, 0.00, 330.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (782, 'INV-20261216-0010', 'hJWXcPO-SJi0ifwrhj-b2RTpA0RKC90k', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 15:11:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (783, 'INV-20261216-0011', 'GUxOBBVtsN5HnmE4yMyWPOPDnl8vbRe6', NULL, 1, NULL, 0, 0, 0.00, 0, 0, 2, '2026-12-16 15:41:00', 279.00, 0.00, 0.00, 279.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (784, 'INV-20260918-0009', 'eOQENtHoLj2JGMFykHtA3oG-FSX3pX4p', 2, 2, NULL, 475, 0, 0.00, 4, 479, 1, '2026-09-18 05:45:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (785, 'INV-20260918-0010', 'wVoytdJaaRGWxPvh5QxVPe4CU-LL1Yrz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 06:00:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (786, 'INV-20260918-0011', 'Tw0tba7ZMMXwMMRQoCnNGrPQ7MmbP4_R', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 09:48:00', 190.00, 0.00, 0.00, 190.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (787, 'INV-20260918-0012', '2_NIUo0FendpUfl7vg90dp8swxfW-KXr', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 09:51:00', 416.00, 0.00, 0.00, 416.00, 'card', 'completed');
INSERT INTO public.sales VALUES (788, 'INV-20260918-0013', 'IVaK9ziDZkQyBs-BflXcidlP9ssCEikG', 2, 2, NULL, 479, 0, 0.00, 5, 484, 1, '2026-09-18 12:20:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (789, 'INV-20260918-0014', 'x_Ggrcd5xWzfrJUWe5qFM11Wr2V3sva1', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 12:28:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (790, 'INV-20260918-0015', 'gJRm0TdPxDRfXMqYlAqwPtrZInF3nOkm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 13:13:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (791, 'INV-20260918-0016', 'bsp8SRnXaGDHZKXYy-F3WRjx6_jy8dLR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 13:20:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (792, 'INV-20260918-0017', 'RUlj4m7ObwCNr801IyJkHjKjS-B2S_ty', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 13:59:00', 864.00, 0.00, 0.00, 864.00, 'online', 'completed');
INSERT INTO public.sales VALUES (793, 'INV-20260918-0018', '6hVi94vmBh_TDgwT5aK30xi94v7G8fEP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-18 15:55:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (794, 'INV-20260919-0010', '8hpEuxYrFclM6eBQA--ffdxShGzNfrzQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 04:04:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (795, 'INV-20260919-0011', '5jvRU7O2Yr5osuW3ucJpkoB2NctVptlH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 04:12:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (796, 'INV-20260919-0012', 'jziqURsn_6Mga_iErkALcwCBLYzCsI-d', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 06:34:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (797, 'INV-20260919-0013', 'TvU9LllH7fvlHaoWKvj2kn8LwjxH96jB', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 10:40:00', 597.00, 0.00, 0.00, 597.00, 'online', 'completed');
INSERT INTO public.sales VALUES (798, 'INV-20260919-0014', 'GjcLnYr4cN47xhEeh_7CrM6K2ZJ7GVdc', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-19 10:51:00', 715.00, 0.00, 0.00, 715.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (799, 'INV-20260919-0015', 'cSNwks8vmFE7gYbL0sfOdSsMhn3adEKg', 2, 2, NULL, 484, 0, 0.00, 2, 486, 1, '2026-09-19 11:05:00', 267.00, 0.00, 0.00, 267.00, 'online', 'completed');
INSERT INTO public.sales VALUES (800, 'INV-20260920-0009', 'perLxRooxVSs5_0efdC9rV0GrourMF0m', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-20 04:00:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (801, 'INV-20260920-0010', 'vxauGz0QwN9OnymksE6FUR7bUoKfhTGl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-20 06:05:00', 891.00, 0.00, 0.00, 891.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (802, 'INV-20260920-0011', 't4EfHc32O9dXRBrkqFtGnZCc9gxDSUc_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-20 06:32:00', 595.00, 0.00, 0.00, 595.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (803, 'INV-20260920-0012', 'LE1C0Y__HrHKLVPfKgdyq8lBBy-t9uJl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-20 12:11:00', 417.00, 0.00, 0.00, 417.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (804, 'INV-20260920-0013', 'RTT30SME3s5ZQswaWZXUnvs9d0_Z32kf', 3, 2, NULL, 495, 0, 0.00, 6, 501, 1, '2026-09-20 14:28:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (805, 'INV-20260921-0013', 'A-HSxpo0RYJdt3b_U0rJGmKIoe7pKsBM', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 05:22:00', 611.00, 0.00, 0.00, 611.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (806, 'INV-20260921-0014', 'v2oWupwUEfeirBRNH3MXgiAhvSbmd4pk', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 07:24:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (807, 'INV-20260921-0015', 'i9o5Tc1F-kpkaUHTKoKUaY1PC8DUmyue', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 07:29:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (808, 'INV-20260921-0016', '050injvqpwK1ReMUwkHtZOjLjolZqTio', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 08:46:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (809, 'INV-20260921-0017', 'WVzweqNAQR_nnXEwqeZFLN2AkU-zWW5I', 3, 2, NULL, 501, 0, 0.00, 4, 505, 1, '2026-09-21 10:37:00', 450.00, 0.00, 0.00, 450.00, 'card', 'completed');
INSERT INTO public.sales VALUES (810, 'INV-20260921-0018', 'dps9ICsohgLuOhx1a2-WNhgGexGjS5Le', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-21 11:24:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (811, 'INV-20260921-0019', 'VrJZUxuLAvhvj0rtcHhqFJ6IzARNoAJL', 2, 2, NULL, 486, 0, 0.00, 1, 487, 1, '2026-09-21 11:37:00', 176.00, 0.00, 0.00, 176.00, 'card', 'completed');
INSERT INTO public.sales VALUES (812, 'INV-20260921-0020', '9lQQ2ntc_HwKDBAANRRj_QwbNGYATQS4', 2, 2, NULL, 487, 0, 0.00, 11, 498, 1, '2026-09-21 15:08:00', 1165.00, 0.00, 0.00, 1165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (813, 'INV-20260922-0009', 'KyvRIATMxPdtSnVzPa_YcrkR0olfVAJ_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 04:28:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (814, 'INV-20260922-0010', 'GvvmnMhCWCPDUuERMpsU5BO05HyproCc', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 06:56:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (815, 'INV-20260922-0011', 'YcRz2OqJlmWVIg9VXLUQqMk6YN3MrlUk', 3, 2, NULL, 505, 0, 0.00, 6, 511, 1, '2026-09-22 08:25:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (816, 'INV-20260922-0012', 'ZkhkW33ccjnKiQE0viowXY6ta7qbVzrv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 09:33:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (817, 'INV-20260922-0013', 'u4PCdS8Oi4uh0FWEpM0eMWnK8fPjfDkt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 11:30:00', 260.00, 13.00, 0.00, 247.00, 'card', 'completed');
INSERT INTO public.sales VALUES (818, 'INV-20260922-0014', 'w5NCi-ULF4xnETfOK0fCMxOPHAiGyAXF', 3, 2, NULL, 511, 0, 0.00, 1, 512, 1, '2026-09-22 11:49:00', 166.00, 0.00, 0.00, 166.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (819, 'INV-20260922-0015', 'CABBHvvpaWJe9uvqFRgIV7T1PBofqu2d', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 12:33:00', 846.00, 0.00, 0.00, 846.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (820, 'INV-20260922-0016', 'byrl--ujCwshCC5oPqJ62pzo00vMCq67', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-22 13:33:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (821, 'INV-20260923-0008', 'PQ55xbrc2bGx8hNSzJr2Bs0829x6wtwe', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 05:36:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (822, 'INV-20260923-0009', 'lnNoF5Ck-Kbz8xYjDvQJuBdEic7hVXLL', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 06:05:00', 560.00, 0.00, 0.00, 560.00, 'card', 'completed');
INSERT INTO public.sales VALUES (823, 'INV-20260923-0010', 'ng1gLyGDf8eFSQzXKyRrEqtiQUrgaBKG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 06:26:00', 486.00, 0.00, 0.00, 486.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (824, 'INV-20260923-0011', 'HPxs4aQFw8g9kHbp8gOzK7QWtb7GLEXr', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 06:45:00', 26.00, 0.00, 0.00, 26.00, 'card', 'completed');
INSERT INTO public.sales VALUES (825, 'INV-20260923-0012', 'ouYEr5xjuldncO1eOPKQIoLBeqWuQahm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 07:20:00', 550.00, 0.00, 0.00, 550.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (826, 'INV-20260923-0013', 'GM7SKmXX2PfkAwL3jd3UeD_E3IgwSW6m', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 09:46:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (827, 'INV-20260923-0014', 'aEFQh9sflAYmbup3Gxe8nUkqaJ7jp3TG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-23 15:27:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (828, 'INV-20260924-0007', 'jHBJnTeq6WOKF6_Y-0T-nZposm7dDdcb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 05:14:00', 771.00, 0.00, 0.00, 771.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (829, 'INV-20260924-0008', 'x8gy5e6IgyCCpsm-tV8vnP11UojF8eQx', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 05:25:00', 296.00, 0.00, 0.00, 296.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (830, 'INV-20260924-0009', 'ycyGPQGwFGzg6Oe8nNV8UAkT6xj4L7zL', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 06:45:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (831, 'INV-20260924-0010', 'mCJ6p7AfM9XlTi1dBDh8DtRNlBFRukkm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 11:44:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (832, 'INV-20260924-0011', '2vbR6rv5avgf5CbhW1_zrWBoJMS1HGW2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 12:32:00', 1125.00, 0.00, 0.00, 1125.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (833, 'INV-20260924-0012', 'Rv7yDfKZzMzkkCGIUo4TQow9TzA7Ckzm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-24 14:36:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (834, 'INV-20260924-0013', 'r7mkhOgWXmLhfgB82lkMRWUnpxPYWDcU', 3, 2, NULL, 512, 0, 0.00, 5, 517, 1, '2026-09-24 14:43:00', 560.00, 0.00, 0.00, 560.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (835, 'INV-20260925-0012', 'HbgoGAnYuUKLIvJs4wYZVKwurxvUYyFO', 2, 2, NULL, 498, 0, 0.00, 4, 502, 1, '2026-09-25 04:14:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (836, 'INV-20260925-0013', 'XsZ43e39JNbgZe_W4TGz-Y4-eN0QZJMd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-25 06:41:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (837, 'INV-20260925-0014', 'HWOM80YNNM443HTJR_Meqg4JIAqIpGz3', 2, 2, NULL, 502, 0, 0.00, 8, 510, 1, '2026-09-25 06:47:00', 861.00, 0.00, 0.00, 861.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (838, 'INV-20260925-0015', '9wS69TkoS5NjRAskoSHcMTLK0cKEmbtF', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-25 07:43:00', 355.00, 0.00, 0.00, 355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (839, 'INV-20260925-0016', '4MTuxAgLMZyWrTX6d6kfNsoo7_InJDVP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-25 13:20:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (840, 'INV-20260925-0017', '52Z-6iPnovpQ6AKHOLuQ0dywydlOYJdE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-25 14:13:00', 469.00, 23.45, 0.00, 445.55, 'cash', 'completed');
INSERT INTO public.sales VALUES (841, 'INV-20260926-0011', 'TbcgNVNfj_cJE8RQyxKmMQ1s52jtyTZA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 05:16:00', 335.00, 0.00, 0.00, 335.00, 'card', 'completed');
INSERT INTO public.sales VALUES (842, 'INV-20260926-0012', 'ioT1dPqpOiiVELBXdgmN8yh0yBb2TmPq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 05:27:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (843, 'INV-20260926-0013', 'P2b70vM9NBifvOO7XF0o3OUE4cuIMugt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 10:25:00', 26.00, 0.00, 0.00, 26.00, 'card', 'completed');
INSERT INTO public.sales VALUES (844, 'INV-20260926-0014', 'bGuNSWU0hahx5v3VGR5qu7PrmalQAkM8', 2, 2, NULL, 510, 0, 0.00, 2, 512, 1, '2026-09-26 11:47:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (845, 'INV-20260926-0015', 'WKefg62YbpTEBtjmLb13WlGTAr-Pef3-', 2, 2, NULL, 512, 0, 0.00, 4, 516, 1, '2026-09-26 12:45:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (846, 'INV-20260926-0016', 'KjWf-yPyeS2Jbl91pHTlOi_B0iu4NVbx', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 12:56:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (847, 'INV-20260926-0017', 'EZyEA6LuSSR7G7SEXu8iYqXTQZSyy_IJ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-26 14:41:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (848, 'INV-20260926-0018', '-pClHdc3PeeMRyK04WNyGViyR_T90g-w', 2, 2, NULL, 516, 0, 0.00, 1, 517, 1, '2026-09-26 15:15:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (849, 'INV-20260926-0019', '8RTAoQ_3cqfTIn8SGHG_di1Aj0eBNnTI', 2, 2, NULL, 517, 0, 0.00, 2, 519, 1, '2026-09-26 15:42:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (850, 'INV-20260927-0010', 'YKiOKs2j1r5DcvfMNve89zlIPJAPYbV3', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 06:25:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (851, 'INV-20260927-0011', 'GVtsovP4zADwMX2oetI8aWOdkTzr72LB', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 08:35:00', 1475.00, 0.00, 0.00, 1475.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (852, 'INV-20260927-0012', 'NKoAoQ4-laV6mLrac5Oyo_JFsny57Ha4', 3, 2, NULL, 517, 0, 0.00, 0, 517, 1, '2026-09-27 08:56:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (853, 'INV-20260927-0013', 'UpJa19YrV4a0sPVeoa3ezPCdNNpK05Nd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 10:43:00', 635.00, 0.00, 0.00, 635.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (854, 'INV-20260927-0014', 'lBE9m25jWo3NmVO11bFS3lk9bpHbin7F', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 12:48:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (855, 'INV-20260927-0015', 'G7f7ZzdXgZU5jcjGRDfvMuDXt5mtSXsm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 13:22:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (856, 'INV-20260927-0016', 'm6UqgkY6VN34SEENeI5BJ1Ew7u33Yv59', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 14:17:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (857, 'INV-20260927-0017', 'ml834BkXG6bU1OOwPYTUxLn-l1LWWAU-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-27 16:00:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (858, 'INV-20260928-0008', 'u7HKcKP9VaAyfyzi7H0NOORQ7BiSpxmO', 2, 2, NULL, 519, 0, 0.00, 14, 533, 1, '2026-09-28 04:29:00', 1430.00, 0.00, 0.00, 1430.00, 'card', 'completed');
INSERT INTO public.sales VALUES (859, 'INV-20260928-0009', 'RWHTGRAeABjM4owODpBWXDPparTF9Pcs', 2, 2, NULL, 533, 0, 0.00, 4, 537, 1, '2026-09-28 05:22:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (860, 'INV-20260928-0010', '5lCcSBzn7YGsHXWm-x1QBR364RjmQVcT', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-28 06:54:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (861, 'INV-20260928-0011', 'qmn5ajm3-stuMyUPI4DU1tFqGReaQTR3', 3, 2, NULL, 517, 0, 0.00, 8, 525, 1, '2026-09-28 12:43:00', 836.00, 0.00, 0.00, 836.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (862, 'INV-20260928-0012', 'tBj7DwVCWquTiXn-HHOPD9YeI5jrA2jM', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-28 13:30:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (863, 'INV-20260928-0013', 'rJC3owbHccKneFD16-Vf3QMBNcczmKle', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-28 14:50:00', 635.00, 0.00, 0.00, 635.00, 'online', 'completed');
INSERT INTO public.sales VALUES (864, 'INV-20260928-0014', '0mrQt7VhsUYxMCXcSvS_ZHf_BKtzoX2h', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-28 14:59:00', 360.00, 18.00, 0.00, 342.00, 'card', 'completed');
INSERT INTO public.sales VALUES (865, 'INV-20260928-0015', 'CdCji5zr9q3oF8OUlJI8lQcj9rlUj32U', 2, 2, NULL, 537, 0, 0.00, 4, 541, 1, '2026-09-28 15:08:00', 400.00, 0.00, 0.00, 400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (866, 'INV-20260929-0009', 'Neb4v-BOyuhrLCd4WTS8ZRniu5Nz8cLD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-29 05:34:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (867, 'INV-20260929-0010', 'P_Wneo4OHZLxu8nUS3-OWNbbiaN73a71', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-29 06:08:00', 3850.00, 0.00, 0.00, 3850.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (868, 'INV-20260929-0011', '49vrMbsxVa3zmnzpq1DQYtIDs2DlBD5E', 2, 2, NULL, 541, 0, 0.00, 4, 545, 1, '2026-09-29 06:10:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (869, 'INV-20260929-0012', 'jQMdGnInDu-wcTL3pIX0lntYPGGlgTLn', 3, 2, NULL, 525, 0, 0.00, 8, 533, 1, '2026-09-29 11:22:00', 885.00, 0.00, 0.00, 885.00, 'online', 'completed');
INSERT INTO public.sales VALUES (870, 'INV-20260929-0013', 'deBuZkacnpiMRtc5gWqSDU3t4dASlYkP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-29 11:39:00', 981.00, 0.00, 0.00, 981.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (871, 'INV-20260929-0014', 'fYSemu5k5G162uZuoNUUnbdezDgGgC5D', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-29 12:54:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (872, 'INV-20260929-0015', 'LGdhsqScb23nxFi9cJblW06XinNZtik2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-29 14:01:00', 1160.00, 0.00, 0.00, 1160.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (873, 'INV-20260930-0010', 'drNR-IM44SlhAyOPtTnSteI_dQLbBKfS', 2, 2, NULL, 545, 0, 0.00, 8, 553, 1, '2026-09-30 05:23:00', 895.00, 0.00, 0.00, 895.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (874, 'INV-20260930-0011', 'Mtdc4OynHhqSmb2LomoKUw8HJcIgQq_m', 2, 2, NULL, 553, 0, 0.00, 9, 562, 1, '2026-09-30 07:52:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (875, 'INV-20260930-0012', 'zEooIvCq2ifT6sZre8ye8QhgC4qu_IWU', 2, 2, NULL, 562, 0, 0.00, 8, 570, 1, '2026-09-30 08:45:00', 830.00, 0.00, 0.00, 830.00, 'online', 'completed');
INSERT INTO public.sales VALUES (876, 'INV-20260930-0013', '5uE77cjZwVVhLTcQHPZHQtwpbvwbrmHi', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-30 10:11:00', 26.00, 1.30, 0.00, 24.70, 'cash', 'completed');
INSERT INTO public.sales VALUES (877, 'INV-20260930-0014', 'sY_KJsslglX0GjKrh3gLmUT1clMOojq_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-30 12:06:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (878, 'INV-20260930-0015', 'FWAKnBGScJr2LQml9PZnxKgMdQujk3Ho', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-09-30 15:05:00', 1320.00, 0.00, 0.00, 1320.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (879, 'INV-20261001-0011', 'wgE9jAz8w3scDPCyXjnQ2u20745ETzff', 2, 2, NULL, 570, 0, 0.00, 8, 578, 1, '2026-10-01 04:32:00', 895.00, 0.00, 0.00, 895.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (880, 'INV-20261001-0012', '1z6D79L4a4Q7xJ7zOiYrZrs3AFDCYLJK', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-01 05:21:00', 450.00, 0.00, 0.00, 450.00, 'online', 'completed');
INSERT INTO public.sales VALUES (881, 'INV-20261001-0013', 'OMl2RG3dRpOEjMYPEfzTT4TsLoO4J7gS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-01 05:22:00', 400.00, 0.00, 0.00, 400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (882, 'INV-20261001-0014', '87h8sBlHR2M3PEEoUtPp9dWc3M7VXaA8', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-01 05:29:00', 926.00, 0.00, 0.00, 926.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (883, 'INV-20261001-0015', 'LvblD4kNT2ZkxwEqvSnbVwzNP3B4xnNr', 2, 2, NULL, 578, 0, 0.00, 3, 581, 1, '2026-10-01 07:08:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (884, 'INV-20261001-0016', 'ToK3gvqUvAqdmqVlar1g9jMgy2bEOTkd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-01 09:39:00', 386.00, 19.30, 0.00, 366.70, 'cash', 'completed');
INSERT INTO public.sales VALUES (885, 'INV-20261001-0017', 'OD-GZQXdJrIik-KP_Ke1nSITzOOVio4e', 3, 2, NULL, 533, 0, 0.00, 4, 537, 1, '2026-10-01 10:29:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (886, 'INV-20261002-0012', 'tQvc3lx-M6eWbyCinjGk2xrwwm9srX8O', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 04:24:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (887, 'INV-20261002-0013', 'SkW1IwpflQttButpdOEg4vtG_HjGmXUd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 05:47:00', 690.00, 0.00, 0.00, 690.00, 'online', 'completed');
INSERT INTO public.sales VALUES (888, 'INV-20261002-0014', 'Fvt_q25HC_URHy8ajje8afDsf7fvfP9z', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 10:35:00', 639.00, 0.00, 0.00, 639.00, 'card', 'completed');
INSERT INTO public.sales VALUES (889, 'INV-20261002-0015', 'YIHGK2Xj35hTPcdAdaqD6428xva8v4Ch', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 10:41:00', 585.00, 0.00, 0.00, 585.00, 'card', 'completed');
INSERT INTO public.sales VALUES (890, 'INV-20261002-0016', 'xVZaAP5pWyjPDLq42z0uIOWOoG1zv5MR', 3, 2, NULL, 537, 0, 0.00, 6, 543, 1, '2026-10-02 11:51:00', 686.00, 0.00, 0.00, 686.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (891, 'INV-20261002-0017', 'sZe0L6onqbxXe5bRTlujTsBl2TT07fPI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 12:13:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (892, 'INV-20261002-0018', 'LwzSRoCBgDZ3PlkNEe5c3HHZW_mHZJlT', 3, 2, NULL, 543, 0, 0.00, 1, 544, 1, '2026-10-02 12:28:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (893, 'INV-20261002-0019', 'mx0sq_FP9P6oH5FK_QfoOjfq31K4FVoI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-02 15:48:00', 635.00, 0.00, 0.00, 635.00, 'card', 'completed');
INSERT INTO public.sales VALUES (894, 'INV-20261003-0010', 'SPi4OpuucAtB4iFBDYrPylJJVTJNRQFk', 3, 2, NULL, 544, 0, 0.00, 2, 546, 1, '2026-10-03 05:44:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (895, 'INV-20261003-0011', 'JSCfTLmWnJazE6HcnuP7p9iLxY1ne5r3', 3, 2, NULL, 546, 0, 0.00, 2, 548, 1, '2026-10-03 07:14:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (896, 'INV-20261003-0012', 'ZUEyvpY7tWYNegtq3YhOKh7YZQE9qpQn', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-03 08:48:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (897, 'INV-20261003-0013', 's8mqAomvHrgS6KUFj5snUxpEbkvtndL0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-03 10:21:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (898, 'INV-20261003-0014', 'sOPGOodvVHk2kBtMCiCn6W-bW398dVOq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-03 10:22:00', 851.00, 0.00, 0.00, 851.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (899, 'INV-20261003-0015', '8PkW0hZ5bPETzByz9S8aSg7OXixMstJG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-03 10:45:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (900, 'INV-20261003-0016', 'bxDHmA9qRuVABw_RHfsXbyDk8QWpInLg', 2, 2, NULL, 581, 0, 0.00, 0, 581, 1, '2026-10-03 15:05:00', 27.00, 0.00, 0.00, 27.00, 'card', 'completed');
INSERT INTO public.sales VALUES (901, 'INV-20261003-0017', 'Q17JoIYNn7RHt6DPqROc6xWsUGykLGFg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-03 15:20:00', 562.00, 0.00, 0.00, 562.00, 'online', 'completed');
INSERT INTO public.sales VALUES (902, 'INV-20261004-0011', 'Pm-Bn1ver8JGY63CP1qcN5SMpFHrzh47', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-04 05:31:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (903, 'INV-20261004-0012', '1CZlpXQsljwDEovowuVUJjmP-2FJ4-W1', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-04 06:13:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (904, 'INV-20261004-0013', 'bFcZmoGYH7-4S97yr871Dcd-PDBAu6rX', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-04 10:55:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (905, 'INV-20261004-0014', 'bUL4hNXqjgcormNzPgiPkM3qGO6ap_I9', 3, 2, NULL, 548, 0, 0.00, 3, 551, 1, '2026-10-04 11:04:00', 352.00, 0.00, 0.00, 352.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (906, 'INV-20261004-0015', 'l2F8yndZKmC1Yo4I3f1G5Fa4MMX4QOO2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-04 11:24:00', 260.00, 0.00, 0.00, 260.00, 'online', 'completed');
INSERT INTO public.sales VALUES (907, 'INV-20261004-0016', 'A2iQQZd-tR7HedhSKPpSaYIF-8Wua9oo', 2, 2, NULL, 581, 0, 0.00, 4, 585, 1, '2026-10-04 14:59:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (908, 'INV-20261004-0017', 'QUCTLefJlXaXpKP1nmGCibdtQ30nTzPe', 2, 2, NULL, 585, 0, 0.00, 0, 585, 1, '2026-10-04 15:08:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (909, 'INV-20261004-0018', '302aGh01PEsuyxUe2W8asnvr-AFn1koj', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-04 15:23:00', 1005.00, 0.00, 0.00, 1005.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (910, 'INV-20261005-0009', 'CnRhR1in6jju_7cQ0jaIzSKu-M7tqw0r', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-05 04:42:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (911, 'INV-20261005-0010', '3gea8la3pqYN9FqJydKveV6eLDF4pNjf', 3, 2, NULL, 551, 0, 0.00, 2, 553, 1, '2026-10-05 04:42:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (912, 'INV-20261005-0011', '9utJOq-IYThfVVwutCkw1fDFa2XBPLjV', 2, 2, NULL, 585, 0, 0.00, 4, 589, 1, '2026-10-05 06:06:00', 486.00, 0.00, 0.00, 486.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (913, 'INV-20261005-0012', '6n_NDtQuARBzZfQT04aOxZNPLGb3XiuU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-05 09:15:00', 599.00, 0.00, 0.00, 599.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (914, 'INV-20261005-0013', '-jYjrM-gNwh1CGLcmRM-Joim92smaeLS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-05 11:37:00', 540.00, 27.00, 0.00, 513.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (915, 'INV-20261005-0014', 'nazzq9jzwyn1bp9oKI05t58L1MPLSv1e', 3, 2, NULL, 553, 0, 0.00, 10, 563, 1, '2026-10-05 13:23:00', 1015.00, 0.00, 0.00, 1015.00, 'card', 'completed');
INSERT INTO public.sales VALUES (916, 'INV-20261005-0015', 'Xh6cNDytlC7kyGMOPDRrn00gR6IJ2eea', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-05 15:23:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (917, 'INV-20261006-0010', 'GTpVUs3cuaoXoR5JNq6yvNxE1OcQD6o7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 05:57:00', 660.00, 0.00, 0.00, 660.00, 'card', 'completed');
INSERT INTO public.sales VALUES (918, 'INV-20261006-0011', 'zcO92CfHpHfIZf-permsXo5dDtIwBgmN', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 07:18:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (919, 'INV-20261006-0012', 'xljZvmYil_pgTUZnS4j1NjOWRABpy18G', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 07:33:00', 826.00, 0.00, 0.00, 826.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (920, 'INV-20261006-0013', 'Eln8OV-juDWUXoxVj4H5zgI-lT_csCke', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 10:21:00', 880.00, 0.00, 0.00, 880.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (921, 'INV-20261006-0014', 'CRNcm9eBvuo9GtesaKfolMxL-OQj-6TB', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 11:47:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (922, 'INV-20261006-0015', 'ig7RA-EmlCTKTnj_mxUhrAmEhSGdbSOu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 14:25:00', 3760.00, 0.00, 0.00, 3760.00, 'card', 'completed');
INSERT INTO public.sales VALUES (923, 'INV-20261006-0016', 'q3hcWSNDJp3FmCHaWeo3b_2YRibrweWn', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 15:35:00', 579.00, 0.00, 0.00, 579.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (924, 'INV-20261006-0017', '3EEfa43P76cKz7G8tdxGt7SOz1GKL9Mt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-06 15:42:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (925, 'INV-20261007-0009', 'ANmUTah-t3S6QQGnoZoiYnA8RDEvx96-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 04:34:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (926, 'INV-20261007-0010', '6BYv7DkMJFv3ksRWtRtq0AZvlRC0cgCG', 3, 2, NULL, 563, 0, 0.00, 3, 566, 1, '2026-10-07 06:42:00', 335.00, 0.00, 0.00, 335.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (927, 'INV-20261007-0011', 'eUJkIXo5xOXoRv2ycdTEg5xpqagUBgln', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 09:11:00', 400.00, 0.00, 0.00, 400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (928, 'INV-20261007-0012', '1qak7pcOT8rrjJqPPy41bb5ZYjoutRsA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 11:07:00', 1126.00, 0.00, 0.00, 1126.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (929, 'INV-20261007-0013', 'XLtabmbsbUCNmWYl0kjgp84jphUHqCoQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 13:57:00', 1041.00, 0.00, 0.00, 1041.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (930, 'INV-20261007-0014', 'dvkFCefIdHqRgYYxYq9d7KnijUdk2Fn_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-07 14:27:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (931, 'INV-20261008-0012', 'tTiKhv691tRXJvL-mUDEZYtisXvJJThO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-08 04:59:00', 39.00, 1.95, 0.00, 37.05, 'online', 'completed');
INSERT INTO public.sales VALUES (932, 'INV-20261008-0013', 'Ki9bPSfZNwE1rH0Qyq-SyCqg3tHDpMGP', 2, 2, NULL, 589, 0, 0.00, 3, 592, 1, '2026-10-08 05:47:00', 420.00, 21.00, 0.00, 399.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (933, 'INV-20261008-0014', '4dKhg34IgQkKbd-8L32uOCNTWbQPgCDG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-08 06:25:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (934, 'INV-20261008-0015', 'dNsnWrdjAhDl_QvSkRiEmL0Zpsc3pm7n', 2, 2, NULL, 592, 0, 0.00, 6, 598, 1, '2026-10-08 11:56:00', 611.00, 0.00, 0.00, 611.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (935, 'INV-20261008-0016', 'w-X9k9cUlaB6eJeaCJEndycZGDW5Ahh4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-08 12:09:00', 585.00, 0.00, 0.00, 585.00, 'card', 'completed');
INSERT INTO public.sales VALUES (936, 'INV-20261008-0017', 'XNyJYJKYs1hMQc9fqcoeVcQZp0KC3OpQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-08 14:27:00', 1240.00, 0.00, 0.00, 1240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (937, 'INV-20261008-0018', 'sUdzxmSMx7l1yybJpVpM2lszXdZOCH-5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-08 15:51:00', 95.00, 0.00, 0.00, 95.00, 'online', 'completed');
INSERT INTO public.sales VALUES (938, 'INV-20261009-0010', 'ZrWoh9K0OO-_HtZKtf-3PyfteIj0DDAJ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 04:47:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (939, 'INV-20261009-0011', 'Hi4pjJd6KNJLhAD1njWA-20_4czUi8zE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 05:49:00', 495.00, 0.00, 0.00, 495.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (940, 'INV-20261009-0012', 'N0D0k1Y83x1V7X2-Y2IKcN4Ijs5P4-0U', 2, 2, NULL, 598, 0, 0.00, 2, 600, 1, '2026-10-09 06:21:00', 215.00, 10.75, 0.00, 204.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (941, 'INV-20261009-0013', 'ygXmr6gOrnNrQ6wtCSrP3Zvv2yS-1oC4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 06:28:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (942, 'INV-20261009-0014', 'U1jilrfa3BGNSITWYmjqZYwGajBcjuOZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 07:37:00', 62.00, 0.00, 0.00, 62.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (943, 'INV-20261009-0015', 'PbKWREreeBAw5ahlIb90C8UbeeulwTy2', 2, 2, NULL, 600, 0, 0.00, 5, 605, 1, '2026-10-09 09:53:00', 585.00, 29.25, 0.00, 555.75, 'online', 'completed');
INSERT INTO public.sales VALUES (944, 'INV-20261009-0016', 'UuKIQ3WC8bCo-3KC17CQLeFT36mjdKkC', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 11:27:00', 420.00, 0.00, 0.00, 420.00, 'online', 'completed');
INSERT INTO public.sales VALUES (945, 'INV-20261009-0017', 'Ndu0ly5pB_ZjBVHDZQURxXE0gHHkmNzP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 12:08:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (946, 'INV-20261009-0018', 'ypxvIoblfXj00mjkKw_FP8ueqUoQrTx-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-09 13:06:00', 540.00, 0.00, 0.00, 540.00, 'card', 'completed');
INSERT INTO public.sales VALUES (947, 'INV-20261009-0019', 'rXry5fH5t8DY75GwIrvlQ7e9-JHoGdiE', 3, 2, NULL, 566, 0, 0.00, 4, 570, 1, '2026-10-09 14:49:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (948, 'INV-20261010-0007', 'Vezqydw_HyY-Q3zAgrlzFaDftLhpl1li', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-10 04:04:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (949, 'INV-20261010-0008', 'gJJzC8lmcozM1ZxPTIjl0lyx61fJ0vQh', 2, 2, NULL, 605, 0, 0.00, 2, 607, 1, '2026-10-10 05:28:00', 293.00, 14.65, 0.00, 278.35, 'cash', 'completed');
INSERT INTO public.sales VALUES (950, 'INV-20261010-0009', '5cNRnW0AKaX6kIzmFlkBMYtnBwIgGld9', 3, 2, NULL, 570, 0, 0.00, 0, 570, 1, '2026-10-10 05:52:00', 95.00, 0.00, 0.00, 95.00, 'online', 'completed');
INSERT INTO public.sales VALUES (951, 'INV-20261010-0010', 'osGP0IL5tb0jNNuQyKdDtIuwLwLDPoG4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-10 06:54:00', 697.00, 0.00, 0.00, 697.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (952, 'INV-20261010-0011', 'YwvWiwpoU7phRyoqBuMKEEugNy4fDfED', 2, 2, NULL, 607, 0, 0.00, 6, 613, 1, '2026-10-10 08:50:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (953, 'INV-20261010-0012', 'WdqiYC1SDbJ4Bro5YjlMCCKZsGrSWhCt', 3, 2, NULL, 570, 0, 0.00, 2, 572, 1, '2026-10-10 12:26:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (954, 'INV-20261010-0013', 'lhztDsZqxfKHBn5cR2JsRGvRhYf87T8d', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-10 14:43:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (955, 'INV-20261011-0009', 'OG-yR1Fxxlvcf4jb6I-bDALrP6VG0ALx', 2, 2, NULL, 613, 0, 0.00, 6, 619, 1, '2026-10-11 06:31:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (956, 'INV-20261011-0010', 'nWKTl29pKRU4Ppt0vFSbTxtC1hR5UwhT', 2, 2, NULL, 619, 0, 0.00, 2, 621, 1, '2026-10-11 06:39:00', 215.00, 0.00, 0.00, 215.00, 'online', 'completed');
INSERT INTO public.sales VALUES (957, 'INV-20261011-0011', 'ukM-F5if7Jnp3Ft3GmoWV7yZRMCeR037', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 06:44:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (958, 'INV-20261011-0012', 'dGEjUpHGgMU-xa9brbQH2LvXFDXu9zhs', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 06:48:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (959, 'INV-20261011-0013', 'fTBKTHi5g-I8Sv72K9cXd8a-Vex_TdQu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 07:20:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (960, 'INV-20261011-0014', '7d2fKfmj19cFOony0dhZxcgJN2VkZ_eD', 3, 2, NULL, 572, 0, 0.00, 3, 575, 1, '2026-10-11 09:08:00', 386.00, 0.00, 0.00, 386.00, 'card', 'completed');
INSERT INTO public.sales VALUES (961, 'INV-20261011-0015', 'dadkn3TxXhBTh71zC3eFJnYAvGe8cH6u', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-11 14:58:00', 399.00, 0.00, 0.00, 399.00, 'card', 'completed');
INSERT INTO public.sales VALUES (962, 'INV-20261012-0009', 'IWlkfQS-VWkEsHki1RUGE0_0NdbwHZRD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-12 04:20:00', 919.00, 0.00, 0.00, 919.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (963, 'INV-20261012-0010', 'j9RV13XwB8VSft5y1CEiZXtZ_4L5tJSJ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-12 05:48:00', 1330.00, 0.00, 0.00, 1330.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (964, 'INV-20261012-0011', 'BL9AYOzZ-5J5gsHeU6z-9uD_tal-iYfP', 3, 2, NULL, 575, 0, 0.00, 2, 577, 1, '2026-10-12 12:51:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (965, 'INV-20261012-0012', 'cPjxGAzbNJpdTh6OTh6p-edQmab7Shci', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-12 14:43:00', 1005.00, 0.00, 0.00, 1005.00, 'card', 'completed');
INSERT INTO public.sales VALUES (966, 'INV-20261012-0013', '2PkKRakYDNaxPP6kklCkV2qWZbseXrMu', 3, 2, NULL, 577, 0, 0.00, 6, 583, 1, '2026-10-12 14:44:00', 656.00, 0.00, 0.00, 656.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (967, 'INV-20261012-0014', 'ZZXqx2v5WJFyRwZ5pKO6uoDiag6hG9In', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-12 15:10:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (968, 'INV-20261013-0012', 'tV-QF5bFIkJoIdW8-VUj8xtX0zI-x-C5', 2, 2, NULL, 621, 0, 0.00, 6, 627, 1, '2026-10-13 05:51:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (969, 'INV-20261013-0013', '-hz10i7N8aIgPzyLAYsOPc1pcgfV13H5', 2, 2, NULL, 627, 0, 0.00, 4, 631, 1, '2026-10-13 06:29:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (970, 'INV-20261013-0014', 'LgdikrKvtJ8dZurgixJvp40BFMZjBlzl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-13 10:41:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (971, 'INV-20261013-0015', 'PCMwGcash9jfgHoBznB1IpJvkj_SKS2a', 3, 2, NULL, 583, 0, 0.00, 8, 591, 1, '2026-10-13 11:59:00', 815.00, 0.00, 0.00, 815.00, 'online', 'completed');
INSERT INTO public.sales VALUES (972, 'INV-20261013-0016', 'KOiMt8PU91xTTeVN56tvzhgaCHeqZreV', 3, 2, NULL, 591, 0, 0.00, 1, 592, 1, '2026-10-13 12:00:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (973, 'INV-20261013-0017', 'Fhgr986l_PKGmbSPrhxO75vr-Tg_givf', 2, 2, NULL, 631, 0, 0.00, 0, 631, 1, '2026-10-13 14:49:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (974, 'INV-20261013-0018', 'qrMYoteOMRbgUg2rxpuWAsrV3h-UlOl8', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-13 15:43:00', 1271.00, 0.00, 0.00, 1271.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (975, 'INV-20261014-0010', 'hK82iTEfd2bZvI3kYdWB-OwsTdNLe2CU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 07:22:00', 1235.00, 0.00, 0.00, 1235.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (976, 'INV-20261014-0011', 'axHTs0OH_sxzdwJCO500JwxigTc-HX5d', 3, 2, NULL, 592, 0, 0.00, 2, 594, 1, '2026-10-14 07:33:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (977, 'INV-20261014-0012', 'PhD200RUEKhDCIJLCIDroyEErsEX9Jl9', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 07:59:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (978, 'INV-20261014-0013', 'laM996tesQAbJioV8vaixL9UhL3uqRjz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 07:59:00', 726.00, 0.00, 0.00, 726.00, 'card', 'completed');
INSERT INTO public.sales VALUES (979, 'INV-20261014-0014', 'XoT0ZeJywz1YWmGjnPZUpOUNOG3JOdR7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 12:15:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (980, 'INV-20261014-0015', 'zwJ5Yl8z3f1Gvo6Hi-gytaf9zRkf1Ko7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 12:30:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (981, 'INV-20261014-0016', 'IW1H6oM1-ntlZbfVV32srqUDUgl7E53P', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 15:24:00', 190.00, 0.00, 0.00, 190.00, 'online', 'completed');
INSERT INTO public.sales VALUES (982, 'INV-20261014-0017', '4NqF8LdP9_t55IQqGNYWKiR66Hn9zflQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-14 15:27:00', 806.00, 0.00, 0.00, 806.00, 'card', 'completed');
INSERT INTO public.sales VALUES (983, 'INV-20261015-0010', 'QB3y451xZO-oYqJH-3Qo9VOgjWBbnhrg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 08:50:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (984, 'INV-20261015-0011', 'qXSms_2nXUkFGb0ME4NmXYY6GGq8KMxy', 3, 2, NULL, 594, 0, 0.00, 2, 596, 1, '2026-10-15 08:56:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (985, 'INV-20261015-0012', '0FFjggT-8QvteofkUrNGxDUfKHX49vbU', 2, 2, NULL, 631, 0, 0.00, 38, 669, 1, '2026-10-15 09:06:00', 3820.00, 0.00, 0.00, 3820.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (986, 'INV-20261015-0013', 'YCcy37trmIdl3s2dMIGiG2Usn-bOEOiE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 09:49:00', 380.00, 0.00, 0.00, 380.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (987, 'INV-20261015-0014', 'QUdPaPkPHiArtSfQq2jYaRY0H_0i89lZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 10:48:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (988, 'INV-20261015-0015', 'hikQymLMYDj3pxTfozh8O68lr79IoqeQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 10:48:00', 215.00, 10.75, 0.00, 204.25, 'cash', 'completed');
INSERT INTO public.sales VALUES (989, 'INV-20261015-0016', 'sOCOeSGwgda1MvjFuF1jJZ-hzXU_0xc-', 3, 2, NULL, 596, 0, 0.00, 7, 603, 1, '2026-10-15 12:35:00', 745.00, 0.00, 0.00, 745.00, 'online', 'completed');
INSERT INTO public.sales VALUES (990, 'INV-20261015-0017', 'sxvceajFdMjE927aAmAwl32yThG1CMgv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 14:23:00', 476.00, 0.00, 0.00, 476.00, 'card', 'completed');
INSERT INTO public.sales VALUES (991, 'INV-20261015-0018', 'cGSQiHNEYp2tIDVXfBA9envu8tNGaA9R', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-15 15:10:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (992, 'INV-20261016-0011', '9MPXb7CXWJmGpXegPVaq51E9VBnzaM_o', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 04:09:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (993, 'INV-20261016-0012', 'q-CRr-PpM0d8Fome65x_0wzCYYfsXGNR', 2, 2, NULL, 669, 0, 0.00, 11, 680, 1, '2026-10-16 07:37:00', 1220.00, 61.00, 0.00, 1159.00, 'card', 'completed');
INSERT INTO public.sales VALUES (994, 'INV-20261016-0013', 'vkiapCpSguuNnJiVhQxqvyvNswv2oYm9', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 07:43:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (995, 'INV-20261016-0014', 'qG0HuDsteoYsShFU6GCZCwsAYptp1T0B', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 11:21:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (996, 'INV-20261016-0015', 'dB6cJW8pGM_O70MYmVPc_DthKQMuD33K', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 12:06:00', 140.00, 0.00, 0.00, 140.00, 'card', 'completed');
INSERT INTO public.sales VALUES (997, 'INV-20261016-0016', 'boebtWdHMEmvjO_0PHIaCdJ80Vzu-E3-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 12:29:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (998, 'INV-20261016-0017', 'cXAbCiAdxSSaf73wGciK1CwUSnfuVNid', 2, 2, NULL, 680, 0, 0.00, 5, 685, 1, '2026-10-16 13:42:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (999, 'INV-20261016-0018', 'cG-drlwB3MbftZ804iINbmCNE0AMcniA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 13:49:00', 771.00, 0.00, 0.00, 771.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1000, 'INV-20261016-0019', 'Lew2A67MSuvZh_4o0T1t0cDGjUd9nSzk', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-16 15:36:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1001, 'INV-20261017-0010', 'fgAxHklKgudiv00LfPWJvvOhNXxGK8Ml', 2, 2, NULL, 685, 0, 0.00, 2, 687, 1, '2026-10-17 05:02:00', 266.00, 0.00, 0.00, 266.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1002, 'INV-20261017-0011', 'VjKkWEEe8KOnYM7lbrnxJ19P9RwoL0Sf', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 06:28:00', 585.00, 0.00, 0.00, 585.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1003, 'INV-20261017-0012', 'yO6kf6fb68yG5GFebqzU0D6SDsS4BS-G', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 08:38:00', 760.00, 0.00, 0.00, 760.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1004, 'INV-20261017-0013', 'PEH0dNpZMXhtRBheAcK3yiKPrwDpsEVH', 2, 2, NULL, 687, 0, 0.00, 1, 688, 1, '2026-10-17 10:16:00', 139.00, 0.00, 0.00, 139.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1005, 'INV-20261017-0014', 'Fa-338N_yqUSwqIPJQXbTEHwOUzf7HWl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 14:20:00', 620.00, 0.00, 0.00, 620.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1006, 'INV-20261017-0015', '7l0K5maRaBDz6n6PyMua2zyCGbBQCEPg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-17 14:44:00', 650.00, 0.00, 0.00, 650.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1007, 'INV-20261018-0008', 'B-XC2Xsr8M5W8m_-dm9ACwYBtoAEYfnt', 2, 2, NULL, 688, 0, 0.00, 0, 688, 1, '2026-10-18 05:34:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1008, 'INV-20261018-0009', 'v6hDCx4uvwCDjiVRsda5ASNETis3VqKi', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-18 07:58:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1009, 'INV-20261018-0010', '4jOavfpMXiAh6wj0Ysjd6z_mLq-S8Rdb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-18 08:20:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1010, 'INV-20261018-0011', 'FUsmykRcelWXRcr10ArhWIsiwrojdGkX', 2, 2, NULL, 688, 0, 0.00, 2, 690, 1, '2026-10-18 09:16:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1011, 'INV-20261018-0012', 'zDsTmNJHMVLQMmSJyJXcLURAPiw9bOuw', 3, 2, NULL, 603, 0, 0.00, 11, 614, 1, '2026-10-18 10:30:00', 1126.00, 0.00, 0.00, 1126.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1012, 'INV-20261018-0013', 'klcj0cUOXheg1PXgImHemITq3bhLL-DA', 3, 2, NULL, 614, 0, 0.00, 2, 616, 1, '2026-10-18 10:52:00', 260.00, 0.00, 0.00, 260.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1013, 'INV-20261018-0014', 'JiwlqAvgpzBgSiyrExV7stMVjI8EK6By', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-18 12:08:00', 1005.00, 0.00, 0.00, 1005.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1014, 'INV-20261018-0015', 'Y-TxPy3DyrDKTnlyiNAVQNsIr6xfpOMu', 3, 2, NULL, 616, 0, 0.00, 8, 624, 1, '2026-10-18 13:13:00', 892.00, 0.00, 0.00, 892.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1015, 'INV-20261019-0009', '4i3ojGjZFvcgCBRdOVN7y_spUzgjC2MA', 3, 2, NULL, 624, 0, 0.00, 2, 626, 1, '2026-10-19 04:35:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1016, 'INV-20261019-0010', 'UqQsvtYV7yucUrus5fnk50JCtbOVLA9A', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 04:48:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1017, 'INV-20261019-0011', 'hBKMaQmNQY7RGpTJVynHyEuq6v8cNt5l', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 04:57:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1018, 'INV-20261019-0012', 'ieH2YX2yhiLulnxp8WvaoEKwU0eomho0', 2, 2, NULL, 690, 0, 0.00, 10, 700, 1, '2026-10-19 05:05:00', 1050.00, 0.00, 0.00, 1050.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1019, 'INV-20261019-0013', 'w3bV7X7udhpsIXUPCfX_dLSyahf2MKjN', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 05:32:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1020, 'INV-20261019-0014', '8ejNYutcQ8RrFhsrRo3fXuf4dqIr4KWu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 07:25:00', 456.00, 0.00, 0.00, 456.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1021, 'INV-20261019-0015', 'XxguOo8B0IJYlqbZzXuB5KsoUv5BNaFH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 08:22:00', 540.00, 0.00, 0.00, 540.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1022, 'INV-20261019-0016', 'rSbDUBoigFJqCEPEjQ9XpQR4Pmr-29G_', 2, 2, NULL, 700, 0, 0.00, 1, 701, 1, '2026-10-19 10:19:00', 140.00, 0.00, 0.00, 140.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1023, 'INV-20261019-0017', 'Zwv8XcFEpRfvYUzGphS-U5Wr5gTa7Diw', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-19 15:25:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1024, 'INV-20261020-0012', 'lqeAk1O2vZxx7lv1cdocKvJ8Yt-5KNZ2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 05:56:00', 551.00, 0.00, 0.00, 551.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1025, 'INV-20261020-0013', 'uRpZ4ReSr1V6EjdOZCYxqxB6yqpB1E4V', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 05:58:00', 1085.00, 0.00, 0.00, 1085.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1026, 'INV-20261020-0014', '-_ggGJgq3oCEI8-yokCBqGExsnYTD1gG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 06:32:00', 1240.00, 0.00, 0.00, 1240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1027, 'INV-20261020-0015', 'zj-4Yc5r_-VarVU0IcngSj2IvrFxv5w3', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 07:04:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1028, 'INV-20261020-0016', 'GnqRthXjsi3nhCqmdwODkGC3g1I3ujOq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 08:26:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1029, 'INV-20261020-0017', 'wE1ISp0zlMqVuTCHaWU4GNbXDaJjDUQ5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 08:37:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1030, 'INV-20261020-0018', 'BGK81SsCjvqwljDX2L3r-LhPXmNBqQmm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 11:43:00', 540.00, 0.00, 0.00, 540.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1031, 'INV-20261020-0019', 'SVgQiwTzmAEktEftK8UDCgWHK_q0jiPl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-20 13:33:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1032, 'INV-20261021-0009', 'L6-kCjqD0g7yOug8Pi_D1Fttl6558XSL', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-21 04:56:00', 881.00, 0.00, 0.00, 881.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1033, 'INV-20261021-0010', 'noWbxr7aL4MseQJYZ3j-QdjUgzQhsCRM', 3, 2, NULL, 626, 0, 0.00, 12, 638, 1, '2026-10-21 05:32:00', 1210.00, 0.00, 0.00, 1210.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1034, 'INV-20261021-0011', 'f0eEneBUx2Cjb9wOzaqv4Ppy68GpxJRA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-21 06:59:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1035, 'INV-20261021-0012', 'buoeiaaDHOkpe5hvLHKOkOnmlXprp16z', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-21 08:40:00', 1080.00, 0.00, 0.00, 1080.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1036, 'INV-20261021-0013', 'R1ScieF8gRRY9hO-dphpJFVRch6Xj0B-', 3, 2, NULL, 638, 0, 0.00, 9, 647, 1, '2026-10-21 13:45:00', 990.00, 0.00, 0.00, 990.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1037, 'INV-20261021-0014', '5pnpFsGG_Gsp8okvo0gluIBPxkXqJXGy', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-21 13:56:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1038, 'INV-20261022-0011', 'lDDwdFah5-JJQVQZzwTR0B-3CIdk-esa', 2, 2, NULL, 701, 0, 0.00, 3, 704, 1, '2026-10-22 04:18:00', 335.00, 0.00, 0.00, 335.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1039, 'INV-20261022-0012', '9Zwg943pyw6wC9Em8DGLTHevCJlc2zw8', 2, 2, NULL, 704, 0, 0.00, 4, 708, 1, '2026-10-22 04:19:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1040, 'INV-20261022-0013', 'pBFtH9rX9Gf3Isx1KoNE9Jsg5DPmry-k', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 04:21:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1041, 'INV-20261022-0014', 'AZdQ0cLm_nyA_vZYsEQUkaykhyKLTe0M', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 04:46:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1042, 'INV-20261022-0015', 'yF_QzdX7ZyDmBDK5BfN2I-QzI9u3ChY7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 05:52:00', 621.00, 0.00, 0.00, 621.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1043, 'INV-20261022-0016', 'VcLtMYu4gp3tH4yrB1TQsh1fyY97jPdj', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 06:48:00', 590.00, 0.00, 0.00, 590.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1044, 'INV-20261022-0017', 'djlN_1-3teqzkuPLFlw3jzM4sV9JHmi7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 06:51:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1045, 'INV-20261022-0018', 'GTlMq0uIkoFyoLXsDbkzhFXEJem5g-V5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 07:52:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1046, 'INV-20261022-0019', 'ZznQxpXoALxLmVYEe_ZRzgiiwzWu3Hbv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-22 15:59:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1047, 'INV-20261023-0012', 'VSsdylOiAiuTks_guUbw_-LNo-Dg8RdI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-23 04:35:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1048, 'INV-20261023-0013', 'nbV6ppcSch-hoqdWQvipVn9-GTNZR9hU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-23 07:25:00', 715.00, 0.00, 0.00, 715.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1049, 'INV-20261023-0014', 'kvYeGD0DbNboKRzZlK-FPRRVH5RkLwAu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-23 10:13:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1050, 'INV-20261023-0015', 'Yf8KZr3jYjXyOkn_jTG61GOejfeF2p-M', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-23 10:46:00', 584.00, 0.00, 0.00, 584.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1051, 'INV-20261023-0016', 'LoKi-IJHuwRH_218mnb3BzsZmtC54NzR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-23 14:43:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1052, 'INV-20261024-0009', 'jO04A89oq2yskjE7N-241doS_wtos_rq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 04:12:00', 1160.00, 0.00, 0.00, 1160.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1053, 'INV-20261024-0010', '3ddyn5VEwGzxE6Ss91kzS7C5LJdF0eR_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 07:26:00', 575.00, 0.00, 0.00, 575.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1054, 'INV-20261024-0011', 'J2VLTOwnvsoI_4f9Dy_u5Vvim5j2HlVd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 09:02:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1055, 'INV-20261024-0012', 'ipIvkgW0Og6Qn9YKNdGj9F7ML3MTxXhb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 09:31:00', 112.00, 0.00, 0.00, 112.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1056, 'INV-20261024-0013', 'ap-akm3F1NcT0YHrJNNxi7V786ydF6B9', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 09:41:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1057, 'INV-20261024-0014', 'pI3v9IXGQL9AY7iseQFXJKv07RgpKvw3', 3, 2, NULL, 647, 0, 0.00, 2, 649, 1, '2026-10-24 11:30:00', 241.00, 0.00, 0.00, 241.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1058, 'INV-20261024-0015', '-VxEXTxmvAvCQnHfjZtmveVojEK5nw1G', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-24 14:20:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1059, 'INV-20261024-0016', 'QLeFXwQXroLdqDnzm9w3jZsvEl4rycWF', 3, 2, NULL, 649, 0, 0.00, 6, 655, 1, '2026-10-24 14:27:00', 677.00, 0.00, 0.00, 677.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1060, 'INV-20261025-0009', 'vKMutGB14QDQuq6Zgz9C5HflhAG5q3l-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-25 08:54:00', 482.00, 0.00, 0.00, 482.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1061, 'INV-20261025-0010', 'YPfM72JCX57BCDtOvxAq_lTd580kpaNv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-25 10:47:00', 716.00, 0.00, 0.00, 716.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1062, 'INV-20261025-0011', 'JDP4wT8YK1pZkiMMALKCEwOpEWFoupDH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-25 14:36:00', 697.00, 0.00, 0.00, 697.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1063, 'INV-20261025-0012', 'IM1bSMH1VcNnbWJsaJYYFTblZZQc6hhI', 3, 2, NULL, 655, 0, 0.00, 0, 655, 1, '2026-10-25 15:03:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1064, 'INV-20261026-0009', '3_hiqCMgcWZ6yMvFv87JILTbF-GCq4ph', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-26 04:10:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1065, 'INV-20261026-0010', '0SJpNDygBet1BsuwyNyGNx20z4pEJKNB', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-26 07:12:00', 650.00, 0.00, 0.00, 650.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1066, 'INV-20261026-0011', '8gZhjjeMspWt1DtQ8a4PvNQGRFweJot9', 2, 2, NULL, 708, 0, 0.00, 13, 721, 1, '2026-10-26 10:23:00', 1365.00, 0.00, 0.00, 1365.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1067, 'INV-20261026-0012', '10nf9nQJsRxap4OAfcpGhx4cMyKMp67n', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-26 11:55:00', 729.00, 0.00, 0.00, 729.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1068, 'INV-20261026-0013', 'xBaqdXvpslgWpecvXLPGB49TZcJMFTrL', 3, 2, NULL, 655, 0, 0.00, 2, 657, 1, '2026-10-26 15:48:00', 296.00, 0.00, 0.00, 296.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1069, 'INV-20261027-0010', 'AX2yuTK95G1bZucc_b_2D3Uuc780UYyB', 2, 2, NULL, 721, 0, 0.00, 5, 726, 1, '2026-10-27 05:03:00', 596.00, 0.00, 0.00, 596.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1070, 'INV-20261027-0011', 'WwDP209fFEw5kC3OfoBZPRxgMyIMbt_P', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 06:27:00', 190.00, 0.00, 0.00, 190.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1071, 'INV-20261027-0012', '_Emx0OfPVdgnGIsjVHK3aPL0d4RHG9zC', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 06:54:00', 39.00, 0.00, 0.00, 39.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1072, 'INV-20261027-0013', 'eCWMZDeKn1wW-hv2HmA_96uD_YSkRMp1', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 12:50:00', 450.00, 22.50, 0.00, 427.50, 'card', 'completed');
INSERT INTO public.sales VALUES (1073, 'INV-20261027-0014', 'Zvl58CuXfizufEjVXOfA_wswd1yF9fP5', 3, 2, NULL, 657, 0, 0.00, 9, 666, 1, '2026-10-27 13:26:00', 960.00, 0.00, 0.00, 960.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1074, 'INV-20261027-0015', '60H3nhIb8uCOA806cRQh3djtBds_Ki2n', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 13:48:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1075, 'INV-20261027-0016', 'xPVfRrDhryMg3AaUys8v7b7lWTeBIiOR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 14:00:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1076, 'INV-20261027-0017', 'b8OTsy5CiJZu4qE8yQBBUAmBDwfdUw-w', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-27 15:47:00', 865.00, 0.00, 0.00, 865.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1077, 'INV-20261028-0010', 'MONgl1osONGaTXwKdNNivvSYSIVya3Kd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-28 05:29:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1078, 'INV-20261028-0011', '5F1JkJl8T6hCuysPvoSyX7XZXJLfeQ7w', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-28 08:57:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1079, 'INV-20261028-0012', 'fzFH3hx6L8dLMLmZ_NGLme7q2ROjB4Do', 2, 2, NULL, 726, 0, 0.00, 6, 732, 1, '2026-10-28 09:16:00', 626.00, 0.00, 0.00, 626.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1080, 'INV-20261028-0013', 'U-yDAqsNCLQQuGriTv-rgytbj-7k8jP_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-28 09:43:00', 901.00, 0.00, 0.00, 901.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1081, 'INV-20261028-0014', 'MAdKHAjSlvfBlgnIqDdEXDuJ5Njxt5Ly', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-28 09:52:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1082, 'INV-20261028-0015', 'LQL-3xAN-4JqESBkH-dG4JSt0ZLI5aJK', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-28 09:59:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1083, 'INV-20261028-0016', 'GLSMFrEul1gfFkohm08G8ssEjKrM2wmX', 2, 2, NULL, 732, 0, 0.00, 2, 734, 1, '2026-10-28 15:33:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1084, 'INV-20261029-0010', 'uLijxLRlxJq_DPoORTb0KUXqQUHHNJw0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 04:15:00', 286.00, 0.00, 0.00, 286.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1085, 'INV-20261029-0011', 'zSPANe9vsE7TezRayLNGhu_l5nynvvm5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 05:30:00', 775.00, 0.00, 0.00, 775.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1086, 'INV-20261029-0012', 'M_4_SPu3abGCrkEZ5Fq8mG2ihtNxE6h4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 06:05:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1087, 'INV-20261029-0013', 'HrrWKfbnV7dgKyNVe_dxiGgIh203dz_X', 3, 2, NULL, 666, 0, 0.00, 2, 668, 1, '2026-10-29 08:49:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1088, 'INV-20261029-0014', 'sO7BDgwnfBxwDlD12O4LzbSCp0-ua3a-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 09:28:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1089, 'INV-20261029-0015', 'HYdnHMKZ9mOKm8vMFy8kMrj61pMwzVkv', 2, 2, NULL, 734, 0, 0.00, 5, 739, 1, '2026-10-29 10:34:00', 560.00, 0.00, 0.00, 560.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1090, 'INV-20261029-0016', 'tD6dunxh7r31KmMnkPqpNdKLBMkjJ7Rf', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 12:32:00', 455.00, 0.00, 0.00, 455.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1091, 'INV-20261029-0017', 'kwgl4t-rCOJzORX8IAH8HZrIbD4NZnBd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-29 13:07:00', 576.00, 0.00, 0.00, 576.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1092, 'INV-20261030-0009', 'qwnln5RUGypZPJTjaHG7HOT6B86_2lzb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 08:10:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1093, 'INV-20261030-0010', 'PbHG3wZRph7fvwBx321h-VDkNMppxU89', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 09:53:00', 450.00, 0.00, 0.00, 450.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1094, 'INV-20261030-0011', 'X_nP4_makZoudDXSSrOjiI6-ETpJ4q2e', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 11:21:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1095, 'INV-20261030-0012', '6-Jr4yMhBptrniSuA8DzF9q4HjTrRKPx', 2, 2, NULL, 739, 0, 0.00, 5, 744, 1, '2026-10-30 13:25:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1096, 'INV-20261030-0013', 'sSTXF9pykWgz0eGZ9Mk9y0BCVya6xa_t', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 13:43:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1097, 'INV-20261030-0014', 'nsIqioO8D2s_60FC35rKhYTbvqGYxT1d', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 14:30:00', 476.00, 0.00, 0.00, 476.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1098, 'INV-20261030-0015', 'hTQLnzLe1EVd7J7NvRmeoS1vNS11wfS2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 15:11:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1099, 'INV-20261030-0016', '-aQBzL35PpfJM3sFaeTdSEhzaSb5W9zY', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-30 15:26:00', 491.00, 0.00, 0.00, 491.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1100, 'INV-20261031-0008', 'coksYpSTlY0SO70MGrM-IywuXrW5woB3', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 05:00:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1101, 'INV-20261031-0009', 'CJDcQdl1vr_C367IEqOXl8V4B1zLQ0Am', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 06:16:00', 656.00, 0.00, 0.00, 656.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1102, 'INV-20261031-0010', 'jHkYnN_MBourG1hTNDCFun4qJjqLM44B', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 06:25:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1103, 'INV-20261031-0011', 'Q9Z3om8QPI0K_SfScxPevv1lq7GS66BX', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 13:21:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1104, 'INV-20261031-0012', 'Q0cYt11wdY0ajz3NNLDVpudCRkg9dhtd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-10-31 14:51:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1105, 'INV-20261031-0013', 'Fuhzrb7PmcUgbf1-B-XukVvQiX2Sl4eg', 2, 2, NULL, 744, 0, 0.00, 9, 753, 1, '2026-10-31 15:26:00', 982.00, 0.00, 0.00, 982.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1106, 'INV-20261101-0011', 'vjZz-X8EjHCvwcOUKCtwGNaDsdm19RDa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 04:08:00', 676.00, 0.00, 0.00, 676.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1107, 'INV-20261101-0012', 'Alg7yzBGNRP90YCKDtZO7SgfPmWUPlCw', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 05:25:00', 920.00, 0.00, 0.00, 920.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1108, 'INV-20261101-0013', 'h_Pm9KG4Wlf2yaDIeLL2u5piWiye936N', 3, 2, NULL, 668, 0, 0.00, 3, 671, 1, '2026-11-01 05:44:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1109, 'INV-20261101-0014', 'CKTp26P1D0bi-tweY5rpPM_6jg-qPWbi', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 05:51:00', 276.00, 0.00, 0.00, 276.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1110, 'INV-20261101-0015', 'usOCwp1ST0KFv4ysQewqFuyj8sOvcy0s', 3, 2, NULL, 671, 0, 0.00, 2, 673, 1, '2026-11-01 10:28:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1111, 'INV-20261101-0016', 'pLyXFiXc_bPrugNOet9izwKmhHZUgxg0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 10:44:00', 540.00, 0.00, 0.00, 540.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1112, 'INV-20261101-0017', 'hgc5zOtuauNgn10a4zb5MsqriN27Vt2r', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-01 15:08:00', 562.00, 0.00, 0.00, 562.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1113, 'INV-20261102-0009', 'tF53cr629ujgdcxn055TbdO0us808uHb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-02 04:02:00', 800.00, 0.00, 0.00, 800.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1114, 'INV-20261102-0010', '_RZvBdrraK5_6uqj3FsAjoqMqcD8cGGs', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-02 04:40:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1115, 'INV-20261102-0011', 'hQ9y_2tYsGYYZjUIkoLUpoXCOsijUP10', 2, 2, NULL, 753, 0, 0.00, 7, 760, 1, '2026-11-02 06:26:00', 740.00, 0.00, 0.00, 740.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1116, 'INV-20261102-0012', 'Gpym6I3pDPOOsms6FVNIAzynhT1tnPjR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-02 06:48:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1117, 'INV-20261102-0013', 'I9aqpMyZIUrA8FqO7NviYGGRaidjH6Nt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-02 09:46:00', 274.00, 0.00, 0.00, 274.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1118, 'INV-20261102-0014', 'oUN3uUfGG3S5QXWRcxQ7BK7ieW1MugWH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-02 13:41:00', 990.00, 0.00, 0.00, 990.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1119, 'INV-20261103-0010', 'kMh__RqV8eFG0IknOUeseLL2sm2bOxMq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 05:56:00', 254.00, 0.00, 0.00, 254.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1120, 'INV-20261103-0011', '680lyENz6OBseodCRFqe-G448uA8NSFh', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 07:46:00', 140.00, 0.00, 0.00, 140.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1121, 'INV-20261103-0012', 'YrOGgOlfG8Zc9gjimOQgTzDQALRaqN31', 2, 2, NULL, 760, 0, 0.00, 14, 774, 1, '2026-11-03 07:51:00', 1455.00, 0.00, 0.00, 1455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1122, 'INV-20261103-0013', 'FGHav91jfEO0gjtbo6-pGo0vIBjhOwjT', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 10:08:00', 715.00, 0.00, 0.00, 715.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1123, 'INV-20261103-0014', 'HpxcKzRFTo2tNheIi2gl2eMogoG9izpK', 3, 2, NULL, 673, 0, 0.00, 3, 676, 1, '2026-11-03 10:57:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1124, 'INV-20261103-0015', 'HBCY--7fcff2aD_qTvoNvme_9h3OaZ7x', 2, 2, NULL, 774, 0, 0.00, 0, 774, 1, '2026-11-03 13:03:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1125, 'INV-20261103-0016', 'ceAChbJp0OeeDSL1vd0-1I78UIU54CUw', 2, 2, NULL, 774, 0, 0.00, 6, 780, 1, '2026-11-03 14:41:00', 650.00, 0.00, 0.00, 650.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1126, 'INV-20261103-0017', 'oStiqXZuKFbhDXqr6S7Wa7myuFa8U-sV', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-03 15:16:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1127, 'INV-20261104-0009', '1G64nRl4eXcUxFcwaI3wW_hF5Kdnft3O', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 05:56:00', 1040.00, 0.00, 0.00, 1040.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1128, 'INV-20261104-0010', 'nGsb9iPLJDKx60GezOmB2fjSo6h2L4mm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 06:27:00', 676.00, 0.00, 0.00, 676.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1129, 'INV-20261104-0011', 'JN3oKLdj6gIzCkgDpz9fFiFZa7mNQ-ZW', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 07:09:00', 560.00, 0.00, 0.00, 560.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1130, 'INV-20261104-0012', 'ot249PpmDiXM7iC2aXS_VpsehTJQKsS1', 2, 2, NULL, 780, 0, 0.00, 0, 780, 1, '2026-11-04 08:20:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1131, 'INV-20261104-0013', 'BkTOWVIPwOKUT9a7vBWVvLyEAybWYt2B', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 08:21:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1132, 'INV-20261104-0014', 'ruSFAGK45tzpc4TOZ6kevoOSfLBRssBQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 12:20:00', 600.00, 0.00, 0.00, 600.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1133, 'INV-20261104-0015', 'kEf0MUgv1tjmH0fIoZIqn_Ixw_eq_XCh', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-04 13:22:00', 755.00, 0.00, 0.00, 755.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1134, 'INV-20261105-0013', 'T9pPDtG4qbQtTEnCVmMcJ0jA-QCVSqzu', 2, 2, NULL, 780, 0, 0.00, 1, 781, 1, '2026-11-05 07:24:00', 190.00, 0.00, 0.00, 190.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1135, 'INV-20261105-0014', 'xw9ZXcaX1OeMmHjhLANLcfysX1RdjhN-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 07:36:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1136, 'INV-20261105-0015', 'NKJSiklma880ehfWKBQIG1CHxFtQZ2r7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 08:39:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1137, 'INV-20261105-0016', '-zjMJ0I2xecT_20vZpALnYWBx0v6JevW', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 10:05:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1138, 'INV-20261105-0017', 'ZC1e-W7dr-A5DmKijFdZuxug6knJzipD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 13:50:00', 3436.00, 0.00, 0.00, 3436.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1139, 'INV-20261105-0018', 'fWCBldYRWI46S1FcksoESo3Y37-1O0-K', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 13:53:00', 1100.00, 55.00, 0.00, 1045.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1140, 'INV-20261105-0019', 'fnnOKh8yzbaIrW4ihmofqQtAC6m8hRGl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 14:23:00', 626.00, 0.00, 0.00, 626.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1141, 'INV-20261105-0020', 'DTH-DOkVKA7yrem1rpGf1x_O5Q7VdyuE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-05 15:55:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1142, 'INV-20261106-0011', 'qefe-nfXUjVLTcFBw4VmPxxjcCuEsBjX', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 05:09:00', 1140.00, 0.00, 0.00, 1140.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1143, 'INV-20261106-0012', 'kddefxXJzSMIPI2zweMnBrMeml2PYyzu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 05:15:00', 166.00, 0.00, 0.00, 166.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1144, 'INV-20261106-0013', 'aIEOturRPO7-gf3k4eduid2McjM49WTb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 06:52:00', 621.00, 0.00, 0.00, 621.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1145, 'INV-20261106-0014', 'aqSexYTmogKumJpo_Ao4-pLHdnI1MnSn', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 08:18:00', 635.00, 0.00, 0.00, 635.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1146, 'INV-20261106-0015', 'FQP00Fu7acaOEmPU_u2GfVvh2dUq3q1H', 3, 2, NULL, 676, 0, 0.00, 7, 683, 1, '2026-11-06 08:23:00', 710.00, 0.00, 0.00, 710.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1147, 'INV-20261106-0016', 'laB1i3pcOKkPAII_91v-L1q6QzpjkrP1', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 09:11:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1148, 'INV-20261106-0017', 'bctutIOBU6N1zGMsOGp_oz9tRl02dsme', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-06 15:27:00', 190.00, 0.00, 0.00, 190.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1149, 'INV-20261107-0009', 'k5P_xrH1lBoSX2JpPM8-hPLM_ep3AL_y', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-07 04:13:00', 897.00, 0.00, 0.00, 897.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1150, 'INV-20261107-0010', 'PDYN7lVnF_xZjTOtS_DW47RQk4ju59tw', 3, 2, NULL, 683, 0, 0.00, 0, 683, 1, '2026-11-07 07:37:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1151, 'INV-20261107-0011', 'RACsm52RUTjpoM-PU-Ei2lzuGvzHmDdO', 3, 2, NULL, 683, 0, 0.00, 10, 693, 1, '2026-11-07 10:55:00', 1002.00, 0.00, 0.00, 1002.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1152, 'INV-20261107-0012', 'TA60LrQS5jDHQ00k-mA5NJ0SuRSALxeI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-07 11:04:00', 585.00, 0.00, 0.00, 585.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1153, 'INV-20261107-0013', '8pJiMDzJUmV_fSMA0LDFboS6gd5m7QfP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-07 12:26:00', 241.00, 0.00, 0.00, 241.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1154, 'INV-20261108-0008', 'Af0w6HjccQJDqUHL44vuPhOrAYg21QWm', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 04:28:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1155, 'INV-20261108-0009', 'VSuElZDkjxeq3zu3iHuaUkMbN9G1eyHE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 06:15:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1156, 'INV-20261108-0010', 'qn42VdX_K-FBUljMs06gfDuAq7eBArqP', 3, 2, NULL, 693, 0, 0.00, 36, 729, 1, '2026-11-08 06:32:00', 3660.00, 0.00, 0.00, 3660.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1157, 'INV-20261108-0011', '61C6YKet4H0NexrrUqVmm-O1CX7cEP_1', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 06:34:00', 800.00, 0.00, 0.00, 800.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1158, 'INV-20261108-0012', 'kYfOBIG60Z5UlWYvZlsZRNfpd7L_iPLt', 3, 2, NULL, 729, 0, 0.00, 6, 735, 1, '2026-11-08 13:01:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1159, 'INV-20261108-0013', 'OcfJ8kg1vDlM3HiYX3hG9g6poiRLyvxZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 13:28:00', 450.00, 0.00, 0.00, 450.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1160, 'INV-20261108-0014', 'FE11o_RxtO-mUlR9P1YOvzF9978u-zmF', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-08 13:32:00', 165.00, 0.00, 0.00, 165.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1161, 'INV-20261109-0009', 'hAPfJgqJVau9Jpo2QBTOryCiL1pGWYj7', 3, 2, NULL, 735, 0, 0.00, 0, 735, 1, '2026-11-09 04:47:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1162, 'INV-20261109-0010', 'LmXm4jX58Yil2-rE6oGZF5qSS4y1Dpv0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-09 06:45:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1163, 'INV-20261109-0011', 'x8f0k4RPpXl5px-rzxuD7vq_cSEExAaX', 3, 2, NULL, 735, 0, 0.00, 6, 741, 1, '2026-11-09 07:37:00', 640.00, 0.00, 0.00, 640.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1164, 'INV-20261109-0012', 'AuZcTn32EWM7JNsilRmRwrC6SK7TvTko', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-09 09:07:00', 450.00, 22.50, 0.00, 427.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (1165, 'INV-20261109-0013', '2c7k07y-e2ITtu14qOLR11TkkuqPLIrg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-09 11:24:00', 780.00, 0.00, 0.00, 780.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1166, 'INV-20261109-0014', 'p4rQeorqbHQUZYDI58yVAl0gL4nTgKMe', 3, 2, NULL, 741, 0, 0.00, 2, 743, 1, '2026-11-09 12:08:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1167, 'INV-20261109-0015', 'zIdiuYoM6PlhxctYkmx0g1_cfLgxRn_j', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-09 14:58:00', 647.00, 0.00, 0.00, 647.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1168, 'INV-20261110-0009', 'Bt0s9zQ1XU7b3Qu1vWnQ4wVBlLX3opAn', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 06:19:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1169, 'INV-20261110-0010', 'cvGhPz-CV2o65Wz8msOt9n4Qe_E-XVsy', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 07:49:00', 140.00, 0.00, 0.00, 140.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1170, 'INV-20261110-0011', 'AVWqrPgHDItx7wxkcJ__cTQN9NnwtyuG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 08:30:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1171, 'INV-20261110-0012', 'fMbg1MB6b_ajeoyxIWVdr-gffaXN6iae', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 09:24:00', 95.00, 0.00, 0.00, 95.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1172, 'INV-20261110-0013', 'C5-u67BJWAROrpzCBo2jIpoPbNeLwR6u', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 10:57:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1173, 'INV-20261110-0014', 'q_F-xbz0KG_kXI0H6XsY20iNDLmP8P8S', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 12:28:00', 486.00, 0.00, 0.00, 486.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1174, 'INV-20261110-0015', 'gGftifHvdxy01iN-N0T11OV_4-ewdfPa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 13:48:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1175, 'INV-20261110-0016', 'VMBnZ4LZ4m9yAyYmGzv4leObAl_OkLdP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 14:48:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1176, 'INV-20261110-0017', '7b_9CAAAJ4aHZ1o6LCWQjGyudQIR9iEP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-10 15:44:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1177, 'INV-20261111-0010', 'JdaIh9tkHyAodihrYEjgXMVzGdg-W76_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-11 10:03:00', 1050.00, 0.00, 0.00, 1050.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1178, 'INV-20261111-0011', 'LWoFB8WNdeddb7EruUfgEbuRuhjkgUhS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-11 10:55:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1179, 'INV-20261111-0012', 'jUUyeeAno3Vo3N9FdoGPHHmhyZFI8hO8', 3, 2, NULL, 743, 0, 0.00, 0, 743, 1, '2026-11-11 12:04:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1180, 'INV-20261111-0013', 'DVcLAl9Pk1VJ4PVpw56BZ9U3-FQQSrjG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-11 13:22:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1181, 'INV-20261111-0014', 'mRyssjT0N0P5ZzVLLct2lgVMKly2vBI5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-11 14:06:00', 241.00, 0.00, 0.00, 241.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1182, 'INV-20261111-0015', 'gnCZyo_ob9Gn__eaESvMtzLIs78AX47_', 3, 2, NULL, 743, 0, 0.00, 6, 749, 1, '2026-11-11 14:27:00', 650.00, 0.00, 0.00, 650.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1183, 'INV-20261112-0009', 'qPOBHlX1SYkrMptllbM-wJlAQXFT0n0u', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-12 10:05:00', 400.00, 0.00, 0.00, 400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1184, 'INV-20261112-0010', '__Vww14xEur8B91K4eeC6cSpBLmGPLbH', 3, 2, NULL, 749, 0, 0.00, 6, 755, 1, '2026-11-12 10:30:00', 621.00, 0.00, 0.00, 621.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1185, 'INV-20261112-0011', 'JqCtrRTP1QkzJ1syvobLs0AF-Zp0fJL5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-12 10:59:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1186, 'INV-20261112-0012', '3rahHDjboHELQXjLMDY4GkXXKGbTxJAt', 2, 2, NULL, 781, 0, 0.00, 2, 783, 1, '2026-11-12 12:49:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1187, 'INV-20261112-0013', 'V3JR6CCo6o7VyaAv_manU2_b-beGcCIZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-12 15:18:00', 806.00, 0.00, 0.00, 806.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1188, 'INV-20261112-0014', '17k0CiuWYscUmYpRDehMSUE15JM2JvGw', 2, 2, NULL, 783, 0, 0.00, 9, 792, 1, '2026-11-12 15:51:00', 965.00, 0.00, 0.00, 965.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1189, 'INV-20261113-0008', 'YZs_qXX3eBpSFv2uIabuy_7iuREbKUMI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-13 04:44:00', 870.00, 0.00, 0.00, 870.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1190, 'INV-20261113-0009', 'B6M-g_uWWIz0hKo4YaDbmdpqeWH98oJ5', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-13 05:21:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1191, 'INV-20261113-0010', 'zYA6P142-1Ut1jGeXGLhqVUoYx2dXg_T', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-13 08:04:00', 251.00, 0.00, 0.00, 251.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1192, 'INV-20261113-0011', 'g-jCWvJPtUV-qH31_GOjM-HDfhzvhA8D', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-13 10:57:00', 455.00, 0.00, 0.00, 455.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1193, 'INV-20261113-0012', 'sVTZKCx1LcoFG4mEhdVOiUfkM_Ie7-J6', 2, 2, NULL, 792, 0, 0.00, 9, 801, 1, '2026-11-13 12:28:00', 971.00, 0.00, 0.00, 971.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1194, 'INV-20261113-0013', 'RE49hjCRwi8LzhE7j7h5E8WSx8y-tvjZ', 2, 2, NULL, 801, 0, 0.00, 1, 802, 1, '2026-11-13 13:54:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1195, 'INV-20261114-0008', '_apX05XYcgLrHFBVJ31leX3Pp9etbN1Y', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 05:18:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1196, 'INV-20261114-0009', '6NckEJkZ-7HHXEgUh-AC9lGkESvG3rsa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 07:40:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1197, 'INV-20261114-0010', 'Id-KG5KS6r2_ogPAzV3c5lSmuz8w8BKa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 08:21:00', 363.00, 0.00, 0.00, 363.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1198, 'INV-20261114-0011', 'Q3ZP-sZGdFQy8NQglbUFDLudSZZv3NOA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 09:28:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1199, 'INV-20261114-0012', '2UKx99d_-XV-PgXG46SfkfZ22oWglhMb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 09:43:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1200, 'INV-20261114-0013', 'CSj36TvENmRdYh5fYQzVCOQ-ZLItWVek', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 13:11:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1201, 'INV-20261114-0014', 't86SUtO8dZF4vCNZ5YBmGsBk9oPdC2sN', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-14 13:57:00', 775.00, 0.00, 0.00, 775.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1202, 'INV-20261115-0009', 'uKZEUFLrLxDG4TzzMfFl8M_ZKpDMf2ck', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-15 04:50:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1203, 'INV-20261115-0010', 'QZ33Bl_B0kzRdWelrrnHkymhEHa0J3kt', 2, 2, NULL, 802, 0, 0.00, 39, 841, 1, '2026-11-15 07:04:00', 3932.00, 0.00, 0.00, 3932.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1204, 'INV-20261115-0011', '7QkmkCsGBSUcKTtfAI39FjBQiHWswdQ6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-15 07:28:00', 512.00, 0.00, 0.00, 512.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1205, 'INV-20261115-0012', 'bLTjPBt-EMZCoJbfT33JH-ibHOVfq2yu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-15 08:40:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1206, 'INV-20261115-0013', '0ddF284oksfobDH9Ct4q-EJXxg68B75y', 2, 2, NULL, 841, 0, 0.00, 2, 843, 1, '2026-11-15 12:30:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1207, 'INV-20261115-0014', '0oeOzZZlOOAnTcdIh_aCxz3JhOnCZqrI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-15 13:05:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1208, 'INV-20261115-0015', 'RvIrxeE3ELlzRTieSUwOqdav8FiDLJ7T', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-15 14:06:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1209, 'INV-20261116-0010', '6sQ5sJiNAfWOPbBd8fk9VlG6f3i4fxy4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-16 04:33:00', 514.00, 0.00, 0.00, 514.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1210, 'INV-20261116-0011', 'HycujNqEucRejn3KQf8gA_xe5pGr6F8d', 2, 2, NULL, 843, 0, 0.00, 5, 848, 1, '2026-11-16 06:35:00', 585.00, 0.00, 0.00, 585.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1211, 'INV-20261116-0012', 'l4JHWGM_hgrMsgOVNpiVhVaowNZcYlri', 2, 2, NULL, 848, 0, 0.00, 0, 848, 1, '2026-11-16 07:08:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1212, 'INV-20261116-0013', 'In_098aeXGh1zi6EQJX8B7OPu1Qq2TPz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-16 08:57:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1213, 'INV-20261116-0014', 'Td9kUbh2RkrD6GQO0eYf-yMa4GDF6J0P', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-16 09:16:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1214, 'INV-20261116-0015', 'q0cPGnQlUXak5sscpMT7pgaAI3SwDPrO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-16 10:00:00', 190.00, 0.00, 0.00, 190.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1215, 'INV-20261116-0016', '9V2Q7qASSmKvi650h3oiCfsafvyawTUb', 2, 2, NULL, 848, 0, 0.00, 4, 852, 1, '2026-11-16 13:56:00', 450.00, 0.00, 0.00, 450.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1216, 'INV-20261116-0017', '4hBQY4eT3neO2AwHJrR4FjgNTkIhQBiS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-16 15:10:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1217, 'INV-20261117-0011', '8Thkue1yJGanlufmtb-ketoTvYdHWIAt', 2, 2, NULL, 852, 0, 0.00, 2, 854, 1, '2026-11-17 05:18:00', 286.00, 0.00, 0.00, 286.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1218, 'INV-20261117-0012', 'JvIVFxLlDWe-0qwHyd91hvBHav5wnOUK', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-17 06:53:00', 276.00, 0.00, 0.00, 276.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1219, 'INV-20261117-0013', 'fNot3vjXZhPrxruZ7pb78f90xZviIadG', 3, 2, NULL, 755, 0, 0.00, 6, 761, 1, '2026-11-17 07:03:00', 620.00, 0.00, 0.00, 620.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1220, 'INV-20261117-0014', '5oTAhHoAcWbMgQWayzdbe-SWXeo1RbGU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-17 09:58:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1221, 'INV-20261117-0015', '2riCC0ZJKMw90l2rJS4D74hoUsevYtPa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-17 11:02:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1222, 'INV-20261117-0016', 'BqcIuiTzde-tpECjkV2edEux1fibO0Xm', 2, 2, NULL, 854, 0, 0.00, 4, 858, 1, '2026-11-17 13:32:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1223, 'INV-20261117-0017', 'ra-E3XWEfPjoQQG5H22uLjtr4tyDimRh', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-17 14:09:00', 430.00, 21.50, 0.00, 408.50, 'cash', 'completed');
INSERT INTO public.sales VALUES (1224, 'INV-20261118-0010', 'BdabbbT_uTEhO8AQ5ODr_EgvURQvY9UU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 04:11:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1225, 'INV-20261118-0011', '-rNhQkInzjYgEcRCsdrfFC-VwINQFEI-', 3, 2, NULL, 761, 0, 0.00, 4, 765, 1, '2026-11-18 04:54:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1226, 'INV-20261118-0012', '_QrQHiwgjJcXV-fJ-nAx2O5qcBJFj1uD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 05:30:00', 585.00, 0.00, 0.00, 585.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1227, 'INV-20261118-0013', 'rjjUp2K5t6l__LVfCWXmTLzwoe4h6CgV', 3, 2, NULL, 765, 0, 0.00, 1, 766, 1, '2026-11-18 06:34:00', 190.00, 0.00, 0.00, 190.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1228, 'INV-20261118-0014', '1b4DSElr2DLzU7T7u8RcppviJe6ZUOYU', 2, 2, NULL, 858, 0, 0.00, 0, 858, 1, '2026-11-18 07:40:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1229, 'INV-20261118-0015', 'vQwW6OAg1i48WQI8WTuk2qZ1xax2f2TA', 2, 2, NULL, 858, 0, 0.00, 4, 862, 1, '2026-11-18 07:44:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1230, 'INV-20261118-0016', 'PLSpWlr7B5ERnc4vUytSFKzk8DDLD_zB', 3, 2, NULL, 766, 0, 0.00, 2, 768, 1, '2026-11-18 07:59:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1231, 'INV-20261118-0017', 'AmzIgj5dxgDAa8bfi_jnrGrvVta0iOKJ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 08:11:00', 3400.00, 0.00, 0.00, 3400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1232, 'INV-20261118-0018', 'Px72jo_9rKqbLEo_lAU7WpGnn2JGsKpf', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 08:30:00', 36.00, 0.00, 0.00, 36.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1233, 'INV-20261118-0019', 'LSuQo0iLan1keORb-uERO7lyrz_wREAa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 08:58:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1234, 'INV-20261118-0020', 'g3Qn57NFHNMKPNZR8xGd4f6GnUeuoE11', 3, 2, NULL, 768, 0, 0.00, 7, 775, 1, '2026-11-18 09:50:00', 755.00, 0.00, 0.00, 755.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1235, 'INV-20261118-0021', 't9SHAvdf3x-1lPrZ_RDb6votDqgjAY3N', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-18 15:45:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1236, 'INV-20261119-0009', 'toqJolHORpaTCEx8w_wvUe5vpTNv7Cf7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-19 07:57:00', 235.00, 0.00, 0.00, 235.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1237, 'INV-20261119-0010', 'fX3XtkjLzkuKoOWPr-Q-q-e1TyqGH4eO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-19 10:28:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1238, 'INV-20261119-0011', 'iW1eAuLX1SPU7vppVsbtQbGkg8ar6mYG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-19 10:41:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1239, 'INV-20261119-0012', 'mA_8D2OVsQoG_NwheP5qcHg1OxbRRGx3', 2, 2, NULL, 862, 0, 0.00, 4, 866, 1, '2026-11-19 11:25:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1240, 'INV-20261119-0013', 'LdSVlLohvGmWiCYYgd-s1i2M1Nj6xpzy', 3, 2, NULL, 775, 0, 0.00, 0, 775, 1, '2026-11-19 11:57:00', 36.00, 0.00, 0.00, 36.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1241, 'INV-20261119-0014', 'Xinn3EDOldWdq-GAsopbR1hsjI5myTr8', 2, 2, NULL, 866, 0, 0.00, 2, 868, 1, '2026-11-19 12:24:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1242, 'INV-20261119-0015', 'oV9asgudhO_a4iWwbEuFCfwa1X4ZU-71', 2, 2, NULL, 868, 0, 0.00, 6, 874, 1, '2026-11-19 14:07:00', 611.00, 0.00, 0.00, 611.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1243, 'INV-20261119-0016', 'BQbMnj93tXpIFdi4o-w-u3Ayv8km2h3Y', 3, 2, NULL, 775, 0, 0.00, 4, 779, 1, '2026-11-19 15:19:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1244, 'INV-20261120-0010', 'hYkp6HGuIQDMX-9-BRuwk2W8xS_gX0wl', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 05:46:00', 420.00, 0.00, 0.00, 420.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1245, 'INV-20261120-0011', 'MOxSrle7K0AMVq8mzU-tJ4K_0JQ5_3rN', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 06:18:00', 450.00, 0.00, 0.00, 450.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1246, 'INV-20261120-0012', '9SRw4vCDz-2O3r6wkpCaX3gFLVb_N0B_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 06:46:00', 480.00, 24.00, 0.00, 456.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1247, 'INV-20261120-0013', 'u75hkytPMxf8PgtlwfE6OVILQP_MAs5E', 3, 2, NULL, 779, 0, 0.00, 2, 781, 1, '2026-11-20 06:51:00', 296.00, 0.00, 0.00, 296.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1248, 'INV-20261120-0014', 'M5pVFcLM3SqtRlbgRdU0t4RQeLzmOPVD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 07:08:00', 765.00, 0.00, 0.00, 765.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1249, 'INV-20261120-0015', '5xUQSbKxe6zMJZsUI04ik5Mt8l8yKQCC', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 09:15:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1250, 'INV-20261120-0016', 'Eyu05F5nY4G2qSnf2VHlQUXs8D5Pu1NE', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-20 10:00:00', 624.00, 0.00, 0.00, 624.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1251, 'INV-20261121-0009', 'DSJGEMBQNBelfFLYkT4z7v4X9JVjsHD0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 06:27:00', 810.00, 0.00, 0.00, 810.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1252, 'INV-20261121-0010', 'xKQhMKne8lz8WD4URjyrW3hwS1p29CDO', 2, 2, NULL, 874, 0, 0.00, 12, 886, 1, '2026-11-21 06:57:00', 1220.00, 0.00, 0.00, 1220.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1253, 'INV-20261121-0011', 'BO-hcSzUreWtYBbk5L0Mqx5YpwtkP657', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 08:58:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1254, 'INV-20261121-0012', '7CyNFUfJyEAu_jFgtbxenXM2LDMagFTQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-21 09:33:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1255, 'INV-20261121-0013', 'micto-K90XLwK9NI_W31rOZ7HAO0gh4d', 2, 2, NULL, 886, 0, 0.00, 1, 887, 1, '2026-11-21 15:04:00', 174.00, 0.00, 0.00, 174.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1256, 'INV-20261122-0010', 'lR3Nh9fqR-CqTfeqTn1C6DMZ3rGYfJDd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-22 09:16:00', 241.00, 0.00, 0.00, 241.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1257, 'INV-20261122-0011', 'bxoGhxbfBPtWW_jP1saawCfrwa_l0sZV', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-22 09:22:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1258, 'INV-20261122-0012', 'jB80uX-mGT7WnGsU-LB2y3x1BG28p5rT', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-22 09:27:00', 715.00, 0.00, 0.00, 715.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1259, 'INV-20261122-0013', 'DNhYXb0mNCKG89IIsSVcultC3BlRf3Iu', 2, 2, NULL, 887, 0, 0.00, 4, 891, 1, '2026-11-22 11:28:00', 472.00, 0.00, 0.00, 472.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1260, 'INV-20261122-0014', 'QL3LFFuKywpiUGc5Mc7opIF3TbKz_Xwl', 3, 2, NULL, 781, 0, 0.00, 0, 781, 1, '2026-11-22 14:37:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1261, 'INV-20261122-0015', 'Z4ZA6L-Xq1jMo1c127S5GLQ2kpmYurA1', 2, 2, NULL, 891, 0, 0.00, 6, 897, 1, '2026-11-22 15:17:00', 660.00, 0.00, 0.00, 660.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1262, 'INV-20261123-0010', 'a-z4gDWnTn8rxa-7zO6HiPml-LEgkdyW', 3, 2, NULL, 781, 0, 0.00, 1, 782, 1, '2026-11-23 04:34:00', 190.00, 0.00, 0.00, 190.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1263, 'INV-20261123-0011', 'KXTaI9GM0jctfs3rk57sqi6fqd38aABt', 3, 2, NULL, 782, 0, 0.00, 11, 793, 1, '2026-11-23 05:08:00', 1140.00, 0.00, 0.00, 1140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1264, 'INV-20261123-0012', 'fbWKixq35mUxwbBKBq2yPtm2X9ekwG37', 2, 2, NULL, 897, 0, 0.00, 4, 901, 1, '2026-11-23 06:16:00', 486.00, 0.00, 0.00, 486.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1265, 'INV-20261123-0013', 'ujF0_WXrxKKcG2YtVGqnVEv3DT0WGHdD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-23 06:26:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1266, 'INV-20261123-0014', 'IyNOo3OokWT4mAqgyDODxMgjn7SZNQ38', 3, 2, NULL, 793, 0, 0.00, 9, 802, 1, '2026-11-23 10:49:00', 900.00, 0.00, 0.00, 900.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1267, 'INV-20261123-0015', 'zeTkcSm89SJv35Iqj0O3GTrHzKZe3k6c', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-23 13:51:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1268, 'INV-20261123-0016', '5Sd1_hXSk8ezQXB3E8BsxgS3uXR5g8oW', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-23 15:27:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1269, 'INV-20261123-0017', 'Q7yQS3dxwJEtLyjH705JhenkqRKTRgP3', 3, 2, NULL, 802, 0, 0.00, 6, 808, 1, '2026-11-23 15:35:00', 690.00, 0.00, 0.00, 690.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1270, 'INV-20261124-0011', 'vaxYj-o46UwWdrEZtqNBf95GA635pT-y', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 04:40:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1271, 'INV-20261124-0012', 'tc34EpEPqASL7CjwKvFGTPCW5BHj6Cjp', 3, 2, NULL, 808, 0, 0.00, 4, 812, 1, '2026-11-24 07:43:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1272, 'INV-20261124-0013', 'Hp2CqEff_oWCTfLrqI9qCKh4t3QMsTxt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 07:48:00', 215.00, 0.00, 0.00, 215.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1273, 'INV-20261124-0014', 'Anz9_57Eio5yvogCEq3x-bgJtNoG8N2u', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 07:51:00', 279.00, 0.00, 0.00, 279.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1274, 'INV-20261124-0015', 'p8etWrRtMFKXO0hO4cbM8Dq3iJ-KqWQ7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 08:41:00', 1040.00, 0.00, 0.00, 1040.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1275, 'INV-20261124-0016', 't_Vervw6zlqGEBkWxs8HSoI-Kw4t2Oof', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 09:01:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1276, 'INV-20261124-0017', 'lNrRYts2B8pJuwANw9sLvOW6czK7zvKm', 2, 2, NULL, 901, 0, 0.00, 2, 903, 1, '2026-11-24 11:14:00', 296.00, 0.00, 0.00, 296.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1277, 'INV-20261124-0018', '5cjFRbadSo1iSoXpJceNq9sqb4CRGfGr', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-24 13:58:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1278, 'INV-20261125-0007', 'qx5nWbeUsNyHHttauXwzOBwT1UMZpJv7', 2, 2, NULL, 903, 0, 0.00, 11, 914, 1, '2026-11-25 04:13:00', 1180.00, 0.00, 0.00, 1180.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1279, 'INV-20261125-0008', '_wK_GCcB9pZf37Ml7ExlxHA8deQnp9lq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 09:51:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1280, 'INV-20261125-0009', 'f6U9a6UU1n39uaJhHXHDAvbFqug9uqiy', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 10:03:00', 575.00, 0.00, 0.00, 575.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1281, 'INV-20261125-0010', 't1mVixfYaW9HyV4eZR_9rBQZjzW1GcSb', 3, 2, NULL, 812, 0, 0.00, 2, 814, 1, '2026-11-25 11:11:00', 276.00, 0.00, 0.00, 276.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1282, 'INV-20261125-0011', 'ftCZh6Oy178F3VjIHnOkbRktcVJUcaDq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 12:17:00', 585.00, 0.00, 0.00, 585.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1283, 'INV-20261125-0012', 'mEeay5cfGNNWyQYjuOHX6VwJ5Ijjb5n4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 13:31:00', 400.00, 0.00, 0.00, 400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1284, 'INV-20261125-0013', 'ksvt-EcbeWSVIxD8QONYo1CfpKw2a4hr', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-25 14:27:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1285, 'INV-20261126-0009', '4IG-XWSikXkLX0De_lahgkYOH0xA5H3R', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-26 04:07:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1286, 'INV-20261126-0010', 'MghJBbEbakGMkUg0PWt8AFmHu_Vu6_0c', 3, 2, NULL, 814, 0, 0.00, 5, 819, 1, '2026-11-26 04:09:00', 585.00, 0.00, 0.00, 585.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1287, 'INV-20261126-0011', 'z557UAl6thZAU62X030Uwxppvw2n29HX', 2, 2, NULL, 914, 0, 0.00, 5, 919, 1, '2026-11-26 05:09:00', 560.00, 0.00, 0.00, 560.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1288, 'INV-20261126-0012', '8yJqPkzV4zwDhTkjcTF4zz1uDKgIqlLu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-26 05:40:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1289, 'INV-20261126-0013', 'VMeoPIRqHIFe7lVsdeaRR6HQdoEK6FgI', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-26 07:28:00', 190.00, 0.00, 0.00, 190.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1290, 'INV-20261126-0014', '1Bly2bxSnqidRinUG7VdWr4BBSyGk3Qt', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-26 09:46:00', 910.00, 0.00, 0.00, 910.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1291, 'INV-20261126-0015', 'RTinGBxsWTms_gObl7WujbjXezEyqf2r', 2, 2, NULL, 919, 0, 0.00, 6, 925, 1, '2026-11-26 11:47:00', 626.00, 0.00, 0.00, 626.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1292, 'INV-20261127-0010', 'PmEJ22GHhmp82qozHK1ZHzgN_j879dHs', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 04:55:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1293, 'INV-20261127-0011', '-in0JdRnQpzz3NtZaZIv3gFObv3ncsp7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 05:13:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1294, 'INV-20261127-0012', 'Zq2hK9R5RfqLfR3iJodDuqWUNCAk9s3A', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 05:48:00', 720.00, 0.00, 0.00, 720.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1295, 'INV-20261127-0013', 'ROxDBvYQqsQeT5t9InS-XNF6nH0sdWbU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 07:11:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1296, 'INV-20261127-0014', 'Yw0C6DWPnI8U1WErYG4tWgR_ChvW67XQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 10:51:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1297, 'INV-20261127-0015', 'FdMSAPNTYhiXKohtuuSg0XtdelxGQnF9', 3, 2, NULL, 819, 0, 0.00, 4, 823, 1, '2026-11-27 11:59:00', 430.00, 0.00, 0.00, 430.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1298, 'INV-20261127-0016', 'cRmGix-b3MV654A9n9zFN_tB0eMsfrgL', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 12:34:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1299, 'INV-20261127-0017', 'rfBF5ShDKx39Q1_v82FKxbzQtJM28-Oc', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-27 13:29:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1300, 'INV-20261127-0018', 'DSd7BWMmodDolg1_QrdkclW4emOYT8M7', 2, 2, NULL, 925, 0, 0.00, 2, 927, 1, '2026-11-27 15:26:00', 271.00, 0.00, 0.00, 271.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1301, 'INV-20261128-0008', 'w4Sw6BZNyAg3lAX_36ooS7vg1jld4UUX', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-28 04:07:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1302, 'INV-20261128-0009', 'BRK4RU0-Oge4NWwOioV4ZWO-8OC3gfrh', 3, 2, NULL, 823, 0, 0.00, 2, 825, 1, '2026-11-28 05:21:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1303, 'INV-20261128-0010', 'IVCwcamdf_cLuckg10SVybFscwXAsEDj', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-28 07:04:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1304, 'INV-20261128-0011', '9vtbhgLrSqbbYfGsrryAQ7KQydysiRi2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-28 08:15:00', 26.00, 1.30, 0.00, 24.70, 'cash', 'completed');
INSERT INTO public.sales VALUES (1305, 'INV-20261128-0012', 'p9pmdARd9853U9HzEdzUTFBdofmpfBIX', 3, 2, NULL, 825, 0, 0.00, 2, 827, 1, '2026-11-28 08:18:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1306, 'INV-20261128-0013', 'MjmFRWs0r2UcOkU-1jzfnTsAMX7MU-xj', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-28 10:31:00', 3495.00, 0.00, 0.00, 3495.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1307, 'INV-20261128-0014', 'IKc_7wF6qOaokuICsE4PZKE8cJrKA349', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-28 12:52:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1308, 'INV-20261128-0015', 'JR9BAjUjFNC711HM2GLLW7ibDwoTNWHc', 3, 2, NULL, 827, 0, 0.00, 9, 836, 1, '2026-11-28 14:38:00', 922.00, 0.00, 0.00, 922.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1309, 'INV-20261128-0016', 'TEl2An3xyLGH8IHwUjntJ1LJdJj2sYuY', 3, 2, NULL, 836, 0, 0.00, 3, 839, 1, '2026-11-28 15:26:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1310, 'INV-20261129-0011', 'TF3LMHLcV7V-RkINWz2CcamUvBD-A1h6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 05:19:00', 310.00, 0.00, 0.00, 310.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1311, 'INV-20261129-0012', 'lH4OxZAotgL3KMtlMQi8q5AjI7BzZ0aS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 06:01:00', 912.00, 0.00, 0.00, 912.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1312, 'INV-20261129-0013', 'bNSi32pCVgQGP0G3K64yhA2R59U8p6lA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 07:43:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1313, 'INV-20261129-0014', 'qgP1Ma6K2_T9Rx1hzV_zeuLJiNirB_kD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 09:49:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1314, 'INV-20261129-0015', 'P2XeaqFPFp98kRMc4BnBd3rcdO2fx-yS', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 10:10:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1315, 'INV-20261129-0016', 'QiRKXfxk-E-8HyHkdhv5EfkoJhkY04KN', 2, 2, NULL, 927, 0, 0.00, 4, 931, 1, '2026-11-29 14:56:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1316, 'INV-20261129-0017', '2xeuwwZ9a4DzkueVBhLMdFyc1aZGTXxE', 2, 2, NULL, 931, 0, 0.00, 34, 965, 1, '2026-11-29 15:03:00', 3400.00, 0.00, 0.00, 3400.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1317, 'INV-20261129-0018', 'JAWUEvc1kE_NEP7woigtmpRQK8ZTbkxg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 15:11:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1318, 'INV-20261129-0019', '6YC4o5RS8IcIW-erskkUa7BYAlFNJ7Ub', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-29 15:47:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1319, 'INV-20261130-0009', 'KGyg40KfNKcKDPHQJ7Pu94R0ai8LJH-9', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 04:30:00', 539.00, 0.00, 0.00, 539.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1320, 'INV-20261130-0010', 'CaMY48Wnw4yfoFQ2Yofqv_hulVl8s9QR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 04:46:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1321, 'INV-20261130-0011', 'A59ezFO6iOxnPA1LxHZ1BMNVBkcxo55e', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 05:03:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1322, 'INV-20261130-0012', 'pRVjxZMNAgVIePVOdDuLDgTXYOVn3mDO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 08:14:00', 240.00, 0.00, 0.00, 240.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1323, 'INV-20261130-0013', '3ejHRt1CNrJQdjh6BWBFHJxeSIh8tgeO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 08:17:00', 640.00, 0.00, 0.00, 640.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1324, 'INV-20261130-0014', 'uB39wiBgLICgcqS0yNehHaSmFtRQNFeX', 2, 2, NULL, 965, 0, 0.00, 0, 965, 1, '2026-11-30 10:03:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1325, 'INV-20261130-0015', 'gjo07lT8rQ_wmwwG2xq8Yacp1eHuDBKz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 10:14:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1326, 'INV-20261130-0016', 'nSMfIuVm-HyiZz_-NzFFtxSS1ApHay_K', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 10:32:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1327, 'INV-20261130-0017', 'yUPVJjgfAMC2pUp7UyWV0M5ZmUeUYUFD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-11-30 15:15:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1328, 'INV-20261201-0011', 'KsCMBHxTb_EIt16dMP5YstWORGrW_y_V', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-01 05:25:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1329, 'INV-20261201-0012', 'iKDSbAdl2lVyZHTtg9v3QpS-yciHMuG_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-01 05:52:00', 494.00, 0.00, 0.00, 494.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1330, 'INV-20261201-0013', 'OFkt1ujLQEgFzR0NgLxknyf7uTkZ7NZr', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-01 06:14:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1331, 'INV-20261201-0014', 'PuLiaQIYRp1ZpyUoe1HQCWYwXDtc3eSZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-01 08:04:00', 1225.00, 0.00, 0.00, 1225.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1332, 'INV-20261201-0015', 'HQ68A3JLpPvnITCRjbSQgwHl_1jKXcpv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-01 12:15:00', 420.00, 0.00, 0.00, 420.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1333, 'INV-20261201-0016', 'S2bsSbuKr0P6HIjhvelN4lv22axDJADP', 3, 2, NULL, 839, 0, 0.00, 0, 839, 1, '2026-12-01 12:54:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1334, 'INV-20261202-0010', 'y61R72hjJo1daL0Lad9gbc4jtD6eFJ9Z', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 04:12:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1335, 'INV-20261202-0011', '2HDr1ae0LCXTn6QGi1hzacHPlWd_WsLR', 2, 2, NULL, 965, 0, 0.00, 5, 970, 1, '2026-12-02 04:16:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1336, 'INV-20261202-0012', 'Z7dYFH5jVbBLUFrr4GIT6xxTxbP7oQI4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 04:32:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1337, 'INV-20261202-0013', 't4ZKjo11fEZA1vg9-TLpxvllgFY7KRLw', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 04:36:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1338, 'INV-20261202-0014', 'pTiXcq7gu-SFy26IPyvqKK_sOkPLcare', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 09:17:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1339, 'INV-20261202-0015', '4QbetiUsMXnswnLLcf65P_CRpYDzxrch', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 09:21:00', 176.00, 0.00, 0.00, 176.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1340, 'INV-20261202-0016', 'YZwJOBfWO09OsXU3AxsU9Qi9ZH-RY4S-', 2, 2, NULL, 970, 0, 0.00, 8, 978, 1, '2026-12-02 10:22:00', 849.00, 0.00, 0.00, 849.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1341, 'INV-20261202-0017', 'ZxvL7OQvW6VnQ8mZJRa6DLylBlw9k2p3', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-02 14:36:00', 420.00, 0.00, 0.00, 420.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1342, 'INV-20261203-0008', 'zWvhxb1AxAig2P5o7v4uhf_XtE-pivBa', 3, 2, NULL, 839, 0, 0.00, 8, 847, 1, '2026-12-03 05:37:00', 801.00, 0.00, 0.00, 801.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1343, 'INV-20261203-0009', 'd4OxZwKqfYoVjsFXkfaDF1ulIK-mcuDz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-03 06:34:00', 360.00, 0.00, 0.00, 360.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1344, 'INV-20261203-0010', 'kCr1fayzYoC3Plz7n_pgn2Dgh81-082w', 3, 2, NULL, 847, 0, 0.00, 0, 847, 1, '2026-12-03 08:56:00', 36.00, 0.00, 0.00, 36.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1345, 'INV-20261203-0011', '0Q9UpS0lFX_taUNE5Vtw55CtSIb55ZJM', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-03 11:10:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1346, 'INV-20261203-0012', 'PipRnLHm0vsJ2wJpCO48d6p7ylC5DjjC', 2, 2, NULL, 978, 0, 0.00, 4, 982, 1, '2026-12-03 11:36:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1347, 'INV-20261203-0013', 'XQw8h0_U16EUCASQspRAmsMxV06PvJsh', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-03 12:54:00', 755.00, 0.00, 0.00, 755.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1348, 'INV-20261203-0014', 'smkt6XyrS4noT4dE_NLsONXGPqV4MsG7', 3, 2, NULL, 847, 0, 0.00, 6, 853, 1, '2026-12-03 13:44:00', 680.00, 0.00, 0.00, 680.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1349, 'INV-20261203-0015', 'TPNp-XLbmdzuKTNbWHWL0kcAS_S3KZ3K', 3, 2, NULL, 853, 0, 0.00, 2, 855, 1, '2026-12-03 13:59:00', 240.00, 0.00, 0.00, 240.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1350, 'INV-20261203-0016', '6dsC-c5Gi5fgAUX-ghEkD5wRG9oQgCHH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-03 14:58:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1351, 'INV-20261204-0013', 'aIx2djHtGBIYYg9cHOLtPCbzhjJ8f6Nx', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 07:47:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1352, 'INV-20261204-0014', 'sFrcV4wCnWOW5LEDLj7lq2hc-1X9Dz3N', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 09:22:00', 426.00, 0.00, 0.00, 426.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1353, 'INV-20261204-0015', 'ywUWH7S7fp8yencReuLl_5snu0pszlIg', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 09:40:00', 1305.00, 0.00, 0.00, 1305.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1354, 'INV-20261204-0016', 'tyY26TfeNz2wID1nq2fiRNayH9zpoR1S', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 10:08:00', 276.00, 0.00, 0.00, 276.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1355, 'INV-20261204-0017', 'xBuyOVyYVjEbjpmSduYX1hOqEpMlKNQb', 2, 2, NULL, 982, 0, 0.00, 1, 983, 1, '2026-12-04 10:43:00', 190.00, 0.00, 0.00, 190.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1356, 'INV-20261204-0018', 'N6mfurXDfCVrYk_buMXt0gHUw2kFkmNB', 2, 2, NULL, 983, 0, 0.00, 2, 985, 1, '2026-12-04 10:55:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1357, 'INV-20261204-0019', 'OfJJ_dziXnW_oJM0SdJGO07sWL0Imx1j', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-04 14:49:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1358, 'INV-20261205-0008', 'LjRDs9PBF523OEJbe_4W0_S7Wzs1RXfQ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 05:33:00', 780.00, 0.00, 0.00, 780.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1359, 'INV-20261205-0009', 'Mp65pKXGzWeDNuzoLqUQ4ijf5mdEoSLw', 2, 2, NULL, 985, 0, 0.00, 0, 985, 1, '2026-12-05 06:14:00', 62.00, 0.00, 0.00, 62.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1360, 'INV-20261205-0010', 'QWnqMBUgNhmILuYddMWzMSy_RmXELpyR', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 07:23:00', 390.00, 0.00, 0.00, 390.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1361, 'INV-20261205-0011', 'GVbOi8Zb58qZaG676vH-a2DEGMNt6If-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 08:02:00', 310.00, 0.00, 0.00, 310.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1362, 'INV-20261205-0012', 'GiLEivggvenN2mR5Tx7OShp9E1IOeize', 2, 2, NULL, 985, 0, 0.00, 3, 988, 1, '2026-12-05 09:27:00', 352.00, 0.00, 0.00, 352.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1363, 'INV-20261205-0013', 'hIMFwqdkJz3rudmCp5_ivXKefakBkePX', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-05 09:41:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1364, 'INV-20261206-0009', 'wgM6ffCnyjE5ZBU37cWvsjFeyCidB6eu', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-06 04:31:00', 27.00, 0.00, 0.00, 27.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1365, 'INV-20261206-0010', 'RNa3GYwuesp6LeCRM3kj2RKMVN0W1qHZ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-06 05:31:00', 515.00, 0.00, 0.00, 515.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1366, 'INV-20261206-0011', 'C8ynCe4tuqe_ni2ALWrRjTomAUS8wqB_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-06 06:14:00', 138.00, 0.00, 0.00, 138.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1367, 'INV-20261206-0012', 'YqbbKVUoggJ8GuLiLtlgECqrhqGwi6ei', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-06 07:08:00', 450.00, 0.00, 0.00, 450.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1368, 'INV-20261206-0013', '0Vkp9e1YbaaXeOibldophldrz-rL_045', 2, 2, NULL, 988, 0, 0.00, 6, 994, 1, '2026-12-06 07:36:00', 605.00, 0.00, 0.00, 605.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1369, 'INV-20261206-0014', 'EWBKJ9dVBJULJ8V2CdrjToGePxW736BY', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-06 08:24:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1370, 'INV-20261206-0015', 'CCIWOeYQHtn_1BQeyjPagI5RtCp9ZqBS', 2, 2, NULL, 994, 0, 0.00, 9, 1003, 1, '2026-12-06 10:46:00', 900.00, 0.00, 0.00, 900.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1371, 'INV-20261206-0016', 'PV9gUVJVYojWC5-uiUQXimPfVgQmX-Hg', 3, 2, NULL, 855, 0, 0.00, 34, 889, 1, '2026-12-06 13:56:00', 3400.00, 0.00, 0.00, 3400.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1372, 'INV-20261206-0017', 'GyWQs-SNp-E1VWyGOZOAyPkSa6eoeVfR', 2, 2, NULL, 1003, 0, 0.00, 5, 1008, 1, '2026-12-06 16:00:00', 500.00, 0.00, 0.00, 500.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1373, 'INV-20261207-0009', 'i7iMLBkg209j4H3SfXSj2LfFVOxE-7W0', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-07 06:16:00', 235.00, 0.00, 0.00, 235.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1374, 'INV-20261207-0010', 'vGpk3FULi0IkxF-eqdCAYeh1U0GtvdXK', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-07 11:08:00', 881.00, 0.00, 0.00, 881.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1375, 'INV-20261207-0011', 'N8OMhckfSX1039zbhqayPpBSHWDPT-f6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-07 11:27:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1376, 'INV-20261207-0012', 'iLNMtgdjYaWdk4C3PFHaBiTYymUV9lEB', 3, 2, NULL, 889, 0, 0.00, 6, 895, 1, '2026-12-07 14:33:00', 690.00, 0.00, 0.00, 690.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1377, 'INV-20261207-0013', 'pvb0vGsfC5JDEHOr4qucccTkDtF4e680', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-07 15:40:00', 601.00, 0.00, 0.00, 601.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1378, 'INV-20261208-0011', 'Dcf9gexqRPn3bqiBDegY7cpcVUjTxyHn', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-08 04:28:00', 190.00, 0.00, 0.00, 190.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1379, 'INV-20261208-0012', 'WuKsYpd3O4D0YlEEy7PQXVsXnI8IWNcd', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-08 07:51:00', 1110.00, 0.00, 0.00, 1110.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1380, 'INV-20261208-0013', 'bOVr6wfDHNnZLWKNivScdYzSp0h_BhJz', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-08 07:57:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1381, 'INV-20261208-0014', 'hfponj1vzH4tnetWg3u5MfjhBN1AwZhF', 2, 2, NULL, 1008, 0, 0.00, 8, 1016, 1, '2026-12-08 10:42:00', 861.00, 0.00, 0.00, 861.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1382, 'INV-20261208-0015', 'YH35ZtyXGq46eLvNae0eN2FMtIsOZvRz', 3, 2, NULL, 895, 0, 0.00, 4, 899, 1, '2026-12-08 12:22:00', 480.00, 0.00, 0.00, 480.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1383, 'INV-20261208-0016', 'JwgbGGIw3p7R5hGMvS03ugZL3AcmYAGk', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-08 14:30:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1384, 'INV-20261208-0017', '5lNWG69qThj82AJOw_87YVsPAcSSOMT_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-08 15:39:00', 990.00, 0.00, 0.00, 990.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1385, 'INV-20261209-0006', 'wmfCb_HNi41CgcTT9r2FN0zyGTPXWYF2', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 06:01:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1386, 'INV-20261209-0007', 'cnIGZ_MuZyBrlXNRvvlNB1EPfLjmdK8H', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 07:39:00', 371.00, 0.00, 0.00, 371.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1387, 'INV-20261209-0008', 'SLgfD-3IqX3wiuF3MkEobFH1O2GliwZD', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 07:52:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1388, 'INV-20261209-0009', 'E0iYfRx1gbRSVpB21FsskVJoiuJNaHhb', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 09:27:00', 39.00, 0.00, 0.00, 39.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1389, 'INV-20261209-0010', 'WTVWN4Xai08oSAqmhZXhwq1O9U2tVIm6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 11:27:00', 1160.00, 0.00, 0.00, 1160.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1390, 'INV-20261209-0011', 'I6ASWqwh6SbbAE2K-yov5QmQHKk66qIf', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 13:20:00', 450.00, 0.00, 0.00, 450.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1391, 'INV-20261209-0012', 'JsdTLoZroZXEB6XO__f6OR5AvP_jQ4TU', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-09 15:26:00', 780.00, 0.00, 0.00, 780.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1392, 'INV-20261210-0009', 'MT0nwrc2QswsrtUoOakwzdnAwtf4Mv_s', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-10 04:24:00', 906.00, 0.00, 0.00, 906.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1393, 'INV-20261210-0010', '2Z1GGUTMTCSwfok_p4Gp2ifq9Jvv9M-X', 2, 2, NULL, 1016, 0, 0.00, 3, 1019, 1, '2026-12-10 05:43:00', 355.00, 0.00, 0.00, 355.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1394, 'INV-20261210-0011', '5d82ogtDCCROin4Ox5PnwvOKIr0ZvgVJ', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-10 07:33:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1395, 'INV-20261210-0012', '2w-8QvPtioAPkyl9GTIpWw4747BlrBUX', 2, 2, NULL, 1019, 0, 0.00, 2, 1021, 1, '2026-12-10 07:44:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1396, 'INV-20261210-0013', '9ZcCMzPU9xrSOJwum9SU6Zay0GJ50Sff', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-10 12:56:00', 140.00, 0.00, 0.00, 140.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1397, 'INV-20261210-0014', '_a5IG5sP_Al11X4wM8TunacBHUOcuZq6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-10 14:52:00', 279.00, 0.00, 0.00, 279.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1398, 'INV-20261210-0015', 'ebibOZNdGp3mwsCr-Kdbrsfht06UzQdP', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-10 15:10:00', 585.00, 0.00, 0.00, 585.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1399, 'INV-20261211-0010', 'vldceHXdmuXL11_4ptjfoCg5jUAAxY9y', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-11 04:31:00', 965.00, 0.00, 0.00, 965.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1400, 'INV-20261211-0011', 'jhhttAZ-XQdXaQgU8noA6PrpFqHqkF1I', 3, 2, NULL, 899, 0, 0.00, 4, 903, 1, '2026-12-11 05:34:00', 450.00, 0.00, 0.00, 450.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1401, 'INV-20261211-0012', 'WubTn7OL7M7_MPRbAISP4sIxrQzGF_8L', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-11 06:38:00', 870.00, 0.00, 0.00, 870.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1402, 'INV-20261211-0013', '3RsIvcNg3OTpat2zkMiHw4glsPxKb7H5', 3, 2, NULL, 903, 0, 0.00, 2, 905, 1, '2026-12-11 07:57:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1403, 'INV-20261211-0014', '3AdKYKUuFEbt8HT8I07C4zT6R8SxGvGq', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-11 07:59:00', 516.00, 0.00, 0.00, 516.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1404, 'INV-20261211-0015', 'Ic1e1-SAVTgf7nAvKixHPZVP807Z1iIy', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-11 08:02:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1405, 'INV-20261212-0012', 'es7bCu-g_ylkY6smMRAsw0n-Y1Tv0gRv', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-12 06:25:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1406, 'INV-20261212-0013', 'OjUdHZBoqEAWRSRffdfQ8Mqe2e5cIxRf', 3, 2, NULL, 905, 0, 0.00, 4, 909, 1, '2026-12-12 07:08:00', 416.00, 0.00, 0.00, 416.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1407, 'INV-20261212-0014', 'Mk7f8Lwk9Okllzmgsi_ZyHZcoEfl-TZ-', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-12 07:53:00', 540.00, 0.00, 0.00, 540.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1408, 'INV-20261212-0015', 'dM_1mXe8RJ0Wkr6qDTr5d8c6QltRXBKq', 2, 2, NULL, 1021, 0, 0.00, 7, 1028, 1, '2026-12-12 09:10:00', 717.00, 0.00, 0.00, 717.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1409, 'INV-20261212-0016', 'KGipla2ZUfXu6emhNR-7HE06RN9M5NDA', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-12 12:04:00', 447.00, 0.00, 0.00, 447.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1410, 'INV-20261212-0017', 'RMG3fc4TZPdvNWI7O39IIwX-MlbFm7X7', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-12 14:06:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1411, 'INV-20261213-0009', 'XR2qrLyzAU6PSBNNKtHS0f8QD_j2oG4S', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-13 05:59:00', 327.00, 0.00, 0.00, 327.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1412, 'INV-20261213-0010', 'YUNXIgrHm3ZAEBcTOalE9fN9byusfhjy', 3, 2, NULL, 909, 0, 0.00, 0, 909, 1, '2026-12-13 06:19:00', 95.00, 0.00, 0.00, 95.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1413, 'INV-20261213-0011', '5YUqsMSTYWlss3rWDgRvmwXk_GN33acE', 3, 2, NULL, 909, 0, 0.00, 3, 912, 1, '2026-12-13 09:58:00', 360.00, 0.00, 0.00, 360.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1414, 'INV-20261213-0012', 'aCZ-IJeE8Iuna_euFLiPie9bktDKQwWN', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-13 12:11:00', 1035.00, 0.00, 0.00, 1035.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1415, 'INV-20261213-0013', 'gf7NEdRW3emN-WNg9XHa67HhQ2hahED6', 2, 2, NULL, 1028, 0, 0.00, 0, 1028, 1, '2026-12-13 13:22:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1416, 'INV-20261213-0014', 'yuysCWNf9ROWfxspMFDKKCPKZ5Nqj1zG', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-13 14:04:00', 3436.00, 0.00, 0.00, 3436.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1417, 'INV-20261213-0015', 'Z5u3WwDCFx-7Fj8Buph1wT5DW3QFJyI-', 3, 2, NULL, 912, 0, 0.00, 2, 914, 1, '2026-12-13 14:41:00', 260.00, 0.00, 0.00, 260.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1418, 'INV-20261214-0009', 'yg4x1cir5PAUfN0nWR_MBkVfYwAaxnfO', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 05:55:00', 585.00, 0.00, 0.00, 585.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1419, 'INV-20261214-0010', 'QUEd5-E2XUhQYvBkX2n0r3HSBQApMyEa', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 06:27:00', 215.00, 0.00, 0.00, 215.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1420, 'INV-20261214-0011', '7IPxHsfv0LSbBuEKLgqKuVzQrDiEXjCH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 06:44:00', 26.00, 0.00, 0.00, 26.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1421, 'INV-20261214-0012', 'iWfURTag1UljlIP0bCHZ6l5amwpI-_e_', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 09:33:00', 131.00, 0.00, 0.00, 131.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1422, 'INV-20261214-0013', 'ytT_xRXnGf5sMXOUPRLvKt10z8iE6v_W', 3, 2, NULL, 914, 0, 0.00, 10, 924, 1, '2026-12-14 11:12:00', 1070.00, 0.00, 0.00, 1070.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1423, 'INV-20261214-0014', 'BzGRP1yRgUaBVFJdwtOagW56hmN1iSfH', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 11:24:00', 480.00, 0.00, 0.00, 480.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1424, 'INV-20261214-0015', '-M_ktPzy1d7PfI1gmpWc5J9olf4lrW1j', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 14:11:00', 140.00, 7.00, 0.00, 133.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1425, 'INV-20261214-0016', 'd0GIW0B4n82sLMUbuhPODCmzmi_0xVca', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-14 15:28:00', 660.00, 0.00, 0.00, 660.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1426, 'INV-20261215-0009', '8qS4xYRltQMAo1yyNWtq8HZSF7t-Y737', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-15 06:40:00', 685.00, 0.00, 0.00, 685.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1427, 'INV-20261215-0010', 'kmxHWvahteGhwERLjEYu-Dti_iFwP0up', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-15 09:23:00', 360.00, 0.00, 0.00, 360.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1428, 'INV-20261215-0011', '8h6fjqefycnC6Aglu3uWgS3FbFAbJDM4', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-15 09:25:00', 240.00, 0.00, 0.00, 240.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1429, 'INV-20261215-0012', 'Gf1buEN62vNo70ox-Lupwf4S-2yxX1fm', 2, 2, NULL, 1028, 0, 0.00, 4, 1032, 1, '2026-12-15 10:10:00', 420.00, 0.00, 0.00, 420.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1430, 'INV-20261215-0013', 'Xm7gLnmUooSwnRtETHlP0dosbhYjWtrL', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-15 13:34:00', 39.00, 0.00, 0.00, 39.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1431, 'INV-20261215-0014', '6j-_gh0c6rqO30lfG6vX2ZLs1bdER24z', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-15 15:18:00', 1060.00, 0.00, 0.00, 1060.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1432, 'INV-20261215-0015', 'is00GwWBD-SQrlIaWpLVHE2A-w5LrlVH', 3, 2, NULL, 924, 0, 0.00, 0, 924, 1, '2026-12-15 15:20:00', 36.00, 1.80, 0.00, 34.20, 'card', 'completed');
INSERT INTO public.sales VALUES (1433, 'INV-20261216-0012', 'ccs6KPktdaFXmPj70CrDaEjU_KFzE_H6', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-16 07:30:00', 396.00, 0.00, 0.00, 396.00, 'online', 'completed');
INSERT INTO public.sales VALUES (1434, 'INV-20261216-0013', 'RdPQ-l5oaob0zYYCcSgQNCafCCtBrzVc', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-16 07:39:00', 489.00, 0.00, 0.00, 489.00, 'cash', 'completed');
INSERT INTO public.sales VALUES (1435, 'INV-20261216-0014', '6amprvMlDy70yMcjda8TZ_03QX-tvnqX', 3, 2, NULL, 924, 0, 0.00, 4, 928, 1, '2026-12-16 11:32:00', 475.00, 0.00, 0.00, 475.00, 'card', 'completed');
INSERT INTO public.sales VALUES (1436, 'INV-20261216-0015', 'ZsG3-cqMUVK1OS-Nc-QU7BenPyLH-e8V', NULL, 2, NULL, 0, 0, 0.00, 0, 0, 1, '2026-12-16 15:04:00', 4200.00, 0.00, 0.00, 4200.00, 'cash', 'completed');


--
-- Data for Name: settings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.settings VALUES ('loyalty_rs_per_point', '100');
INSERT INTO public.settings VALUES ('loyalty_point_value', '1');
INSERT INTO public.settings VALUES ('loyalty_expiry_months', '0');


--
-- Data for Name: stock_movements; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.stock_movements VALUES (1, 1, 1, 1, 'purchase', 892, 892, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (2, 1, 2, 1, 'purchase', 120, 120, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (3, 2, 3, 1, 'purchase', 405, 405, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (4, 3, 4, 1, 'purchase', 145, 145, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (5, 4, 5, 1, 'purchase', 184, 184, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (6, 4, 6, 1, 'purchase', 25, 25, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (7, 5, 7, 1, 'purchase', 169, 169, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (8, 6, 8, 1, 'purchase', 149, 149, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (9, 7, 9, 1, 'purchase', 258, 258, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (10, 8, 10, 1, 'purchase', 18, 18, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (11, 9, 11, 1, 'purchase', 539, 539, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (12, 10, 12, 1, 'purchase', 214, 214, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (13, 11, 13, 1, 'purchase', 445, 445, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (14, 12, 14, 1, 'purchase', 205, 205, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (15, 13, 15, 1, 'purchase', 22, 22, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (16, 14, 16, 1, 'purchase', 167, 167, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (17, 15, 17, 1, 'purchase', 88, 88, 'Demo seed: received on PO-DEMO-002', 'purchase', 2, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (18, 16, 18, 1, 'purchase', 60, 60, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (19, 17, 19, 1, 'purchase', 139, 139, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (20, 18, 20, 1, 'purchase', 14, 14, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (21, 18, 21, 1, 'purchase', 82, 82, 'Demo seed: received on PO-DEMO-003', 'purchase', 3, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (22, 19, 22, 1, 'purchase', 66, 66, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (23, 20, 23, 1, 'purchase', 40, 40, 'Demo seed: received on PO-DEMO-001', 'purchase', 1, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1085, 2, 3, 1, 'damaged', -4, 206, 'Demo: box damaged in storage', 'batch', NULL, 1, '2026-11-27 06:00:00');
INSERT INTO public.stock_movements VALUES (1283, 6, 8, 1, 'missing', -18, 50, 'Demo: count mismatch found during shelf check', 'batch', NULL, 1, '2026-12-11 06:00:00');
INSERT INTO public.stock_movements VALUES (24, 15, 17, 1, 'sale', -1, 87, 'Sale INV-20260918-0001', 'sale', 1, 2, '2026-09-18 04:57:00');
INSERT INTO public.stock_movements VALUES (25, 1, 1, 1, 'sale', -7, 885, 'Sale INV-20260918-0001', 'sale', 1, 2, '2026-09-18 04:57:00');
INSERT INTO public.stock_movements VALUES (26, 9, 11, 1, 'sale', -4, 535, 'Sale INV-20260918-0002', 'sale', 2, 2, '2026-09-18 05:21:00');
INSERT INTO public.stock_movements VALUES (27, 2, 3, 1, 'sale', -3, 402, 'Sale INV-20260918-0002', 'sale', 2, 2, '2026-09-18 05:21:00');
INSERT INTO public.stock_movements VALUES (28, 14, 16, 1, 'sale', -2, 165, 'Sale INV-20260918-0003', 'sale', 3, 2, '2026-09-18 06:46:00');
INSERT INTO public.stock_movements VALUES (29, 5, 7, 1, 'sale', -1, 168, 'Sale INV-20260918-0003', 'sale', 3, 2, '2026-09-18 06:46:00');
INSERT INTO public.stock_movements VALUES (30, 7, 9, 1, 'sale', -2, 256, 'Sale INV-20260918-0004', 'sale', 4, 2, '2026-09-18 08:36:00');
INSERT INTO public.stock_movements VALUES (31, 3, 4, 1, 'sale', -1, 144, 'Sale INV-20260918-0004', 'sale', 4, 2, '2026-09-18 08:36:00');
INSERT INTO public.stock_movements VALUES (32, 17, 19, 1, 'sale', -1, 138, 'Sale INV-20260918-0004', 'sale', 4, 2, '2026-09-18 08:36:00');
INSERT INTO public.stock_movements VALUES (33, 11, 13, 1, 'sale', -3, 442, 'Sale INV-20260918-0005', 'sale', 5, 2, '2026-09-18 09:52:00');
INSERT INTO public.stock_movements VALUES (34, 4, 5, 1, 'sale', -2, 182, 'Sale INV-20260918-0005', 'sale', 5, 2, '2026-09-18 09:52:00');
INSERT INTO public.stock_movements VALUES (35, 12, 14, 1, 'sale', -2, 203, 'Sale INV-20260918-0006', 'sale', 6, 2, '2026-09-18 10:27:00');
INSERT INTO public.stock_movements VALUES (36, 10, 12, 1, 'sale', -2, 212, 'Sale INV-20260918-0007', 'sale', 7, 2, '2026-09-18 13:51:00');
INSERT INTO public.stock_movements VALUES (37, 18, 21, 1, 'sale', -1, 81, 'Sale INV-20260918-0007', 'sale', 7, 2, '2026-09-18 13:51:00');
INSERT INTO public.stock_movements VALUES (38, 6, 8, 1, 'sale', -1, 148, 'Sale INV-20260918-0008', 'sale', 8, 2, '2026-09-18 14:23:00');
INSERT INTO public.stock_movements VALUES (39, 7, 9, 1, 'sale', -1, 255, 'Sale INV-20260919-0001', 'sale', 9, 2, '2026-09-19 05:10:00');
INSERT INTO public.stock_movements VALUES (40, 15, 17, 1, 'sale', -1, 86, 'Sale INV-20260919-0001', 'sale', 9, 2, '2026-09-19 05:10:00');
INSERT INTO public.stock_movements VALUES (41, 12, 14, 1, 'sale', -1, 202, 'Sale INV-20260919-0001', 'sale', 9, 2, '2026-09-19 05:10:00');
INSERT INTO public.stock_movements VALUES (42, 11, 13, 1, 'sale', -3, 439, 'Sale INV-20260919-0002', 'sale', 10, 1, '2026-09-19 08:05:00');
INSERT INTO public.stock_movements VALUES (43, 19, 22, 1, 'sale', -1, 65, 'Sale INV-20260919-0002', 'sale', 10, 1, '2026-09-19 08:05:00');
INSERT INTO public.stock_movements VALUES (44, 1, 1, 1, 'sale', -6, 879, 'Sale INV-20260919-0003', 'sale', 11, 2, '2026-09-19 09:00:00');
INSERT INTO public.stock_movements VALUES (45, 6, 8, 1, 'sale', -1, 147, 'Sale INV-20260919-0004', 'sale', 12, 2, '2026-09-19 12:32:00');
INSERT INTO public.stock_movements VALUES (46, 14, 16, 1, 'sale', -1, 164, 'Sale INV-20260919-0004', 'sale', 12, 2, '2026-09-19 12:32:00');
INSERT INTO public.stock_movements VALUES (47, 2, 3, 1, 'sale', -2, 400, 'Sale INV-20260919-0005', 'sale', 13, 2, '2026-09-19 13:12:00');
INSERT INTO public.stock_movements VALUES (48, 3, 4, 1, 'sale', -1, 143, 'Sale INV-20260919-0006', 'sale', 14, 2, '2026-09-19 13:22:00');
INSERT INTO public.stock_movements VALUES (49, 20, 23, 1, 'sale', -1, 39, 'Sale INV-20260919-0006', 'sale', 14, 2, '2026-09-19 13:22:00');
INSERT INTO public.stock_movements VALUES (50, 17, 19, 1, 'sale', -1, 137, 'Sale INV-20260919-0006', 'sale', 14, 2, '2026-09-19 13:22:00');
INSERT INTO public.stock_movements VALUES (51, 4, 5, 1, 'sale', -1, 181, 'Sale INV-20260919-0007', 'sale', 15, 2, '2026-09-19 14:13:00');
INSERT INTO public.stock_movements VALUES (52, 9, 11, 1, 'sale', -3, 532, 'Sale INV-20260919-0008', 'sale', 16, 2, '2026-09-19 14:54:00');
INSERT INTO public.stock_movements VALUES (53, 5, 7, 1, 'sale', -1, 167, 'Sale INV-20260919-0008', 'sale', 16, 2, '2026-09-19 14:54:00');
INSERT INTO public.stock_movements VALUES (54, 10, 12, 1, 'sale', -2, 210, 'Sale INV-20260919-0009', 'sale', 17, 2, '2026-09-19 15:38:00');
INSERT INTO public.stock_movements VALUES (55, 18, 21, 1, 'sale', -1, 80, 'Sale INV-20260920-0001', 'sale', 18, 2, '2026-09-20 05:02:00');
INSERT INTO public.stock_movements VALUES (56, 1, 1, 1, 'sale', -5, 874, 'Sale INV-20260920-0002', 'sale', 19, 1, '2026-09-20 05:17:00');
INSERT INTO public.stock_movements VALUES (57, 2, 3, 1, 'sale', -2, 398, 'Sale INV-20260920-0003', 'sale', 20, 2, '2026-09-20 05:35:00');
INSERT INTO public.stock_movements VALUES (58, 14, 16, 1, 'sale', -1, 163, 'Sale INV-20260920-0004', 'sale', 21, 2, '2026-09-20 06:38:00');
INSERT INTO public.stock_movements VALUES (59, 3, 4, 1, 'sale', -1, 142, 'Sale INV-20260920-0004', 'sale', 21, 2, '2026-09-20 06:38:00');
INSERT INTO public.stock_movements VALUES (60, 6, 8, 1, 'sale', -1, 146, 'Sale INV-20260920-0005', 'sale', 22, 2, '2026-09-20 07:14:00');
INSERT INTO public.stock_movements VALUES (61, 7, 9, 1, 'sale', -2, 253, 'Sale INV-20260920-0006', 'sale', 23, 1, '2026-09-20 07:38:00');
INSERT INTO public.stock_movements VALUES (62, 12, 14, 1, 'sale', -2, 200, 'Sale INV-20260920-0006', 'sale', 23, 1, '2026-09-20 07:38:00');
INSERT INTO public.stock_movements VALUES (63, 4, 5, 1, 'sale', -1, 180, 'Sale INV-20260920-0006', 'sale', 23, 1, '2026-09-20 07:38:00');
INSERT INTO public.stock_movements VALUES (64, 9, 11, 1, 'sale', -3, 529, 'Sale INV-20260920-0007', 'sale', 24, 2, '2026-09-20 08:31:00');
INSERT INTO public.stock_movements VALUES (65, 17, 19, 1, 'sale', -1, 136, 'Sale INV-20260920-0007', 'sale', 24, 2, '2026-09-20 08:31:00');
INSERT INTO public.stock_movements VALUES (66, 11, 13, 1, 'sale', -3, 436, 'Sale INV-20260920-0007', 'sale', 24, 2, '2026-09-20 08:31:00');
INSERT INTO public.stock_movements VALUES (67, 5, 7, 1, 'sale', -1, 166, 'Sale INV-20260920-0008', 'sale', 25, 2, '2026-09-20 11:58:00');
INSERT INTO public.stock_movements VALUES (68, 20, 23, 1, 'sale', -1, 38, 'Sale INV-20260920-0008', 'sale', 25, 2, '2026-09-20 11:58:00');
INSERT INTO public.stock_movements VALUES (69, 10, 12, 1, 'sale', -2, 208, 'Sale INV-20260920-0008', 'sale', 25, 2, '2026-09-20 11:58:00');
INSERT INTO public.stock_movements VALUES (70, 18, 21, 1, 'sale', -1, 79, 'Sale INV-20260921-0001', 'sale', 26, 1, '2026-09-21 04:42:00');
INSERT INTO public.stock_movements VALUES (71, 6, 8, 1, 'sale', -1, 145, 'Sale INV-20260921-0002', 'sale', 27, 2, '2026-09-21 04:45:00');
INSERT INTO public.stock_movements VALUES (72, 20, 23, 1, 'sale', -1, 37, 'Sale INV-20260921-0002', 'sale', 27, 2, '2026-09-21 04:45:00');
INSERT INTO public.stock_movements VALUES (73, 12, 14, 1, 'sale', -1, 199, 'Sale INV-20260921-0003', 'sale', 28, 2, '2026-09-21 07:35:00');
INSERT INTO public.stock_movements VALUES (74, 14, 16, 1, 'sale', -1, 162, 'Sale INV-20260921-0004', 'sale', 29, 2, '2026-09-21 08:30:00');
INSERT INTO public.stock_movements VALUES (75, 9, 11, 1, 'sale', -4, 525, 'Sale INV-20260921-0005', 'sale', 30, 2, '2026-09-21 08:51:00');
INSERT INTO public.stock_movements VALUES (76, 11, 13, 1, 'sale', -3, 433, 'Sale INV-20260921-0005', 'sale', 30, 2, '2026-09-21 08:51:00');
INSERT INTO public.stock_movements VALUES (77, 4, 5, 1, 'sale', -1, 179, 'Sale INV-20260921-0006', 'sale', 31, 2, '2026-09-21 11:32:00');
INSERT INTO public.stock_movements VALUES (78, 10, 12, 1, 'sale', -2, 206, 'Sale INV-20260921-0007', 'sale', 32, 1, '2026-09-21 11:49:00');
INSERT INTO public.stock_movements VALUES (79, 17, 19, 1, 'sale', -1, 135, 'Sale INV-20260921-0008', 'sale', 33, 2, '2026-09-21 12:37:00');
INSERT INTO public.stock_movements VALUES (80, 15, 17, 1, 'sale', -1, 85, 'Sale INV-20260921-0008', 'sale', 33, 2, '2026-09-21 12:37:00');
INSERT INTO public.stock_movements VALUES (81, 1, 1, 1, 'sale', -7, 867, 'Sale INV-20260921-0009', 'sale', 34, 2, '2026-09-21 12:38:00');
INSERT INTO public.stock_movements VALUES (82, 5, 7, 1, 'sale', -1, 165, 'Sale INV-20260921-0010', 'sale', 35, 2, '2026-09-21 13:18:00');
INSERT INTO public.stock_movements VALUES (83, 2, 3, 1, 'sale', -3, 395, 'Sale INV-20260921-0011', 'sale', 36, 2, '2026-09-21 14:19:00');
INSERT INTO public.stock_movements VALUES (84, 7, 9, 1, 'sale', -2, 251, 'Sale INV-20260921-0011', 'sale', 36, 2, '2026-09-21 14:19:00');
INSERT INTO public.stock_movements VALUES (85, 3, 4, 1, 'sale', -2, 140, 'Sale INV-20260921-0012', 'sale', 37, 2, '2026-09-21 15:23:00');
INSERT INTO public.stock_movements VALUES (86, 7, 9, 1, 'sale', -2, 249, 'Sale INV-20260922-0001', 'sale', 38, 2, '2026-09-22 07:02:00');
INSERT INTO public.stock_movements VALUES (87, 5, 7, 1, 'sale', -1, 164, 'Sale INV-20260922-0001', 'sale', 38, 2, '2026-09-22 07:02:00');
INSERT INTO public.stock_movements VALUES (88, 14, 16, 1, 'sale', -1, 161, 'Sale INV-20260922-0002', 'sale', 39, 2, '2026-09-22 08:20:00');
INSERT INTO public.stock_movements VALUES (89, 9, 11, 1, 'sale', -4, 521, 'Sale INV-20260922-0003', 'sale', 40, 2, '2026-09-22 09:07:00');
INSERT INTO public.stock_movements VALUES (90, 6, 8, 1, 'sale', -1, 144, 'Sale INV-20260922-0004', 'sale', 41, 2, '2026-09-22 09:21:00');
INSERT INTO public.stock_movements VALUES (91, 17, 19, 1, 'sale', -1, 134, 'Sale INV-20260922-0004', 'sale', 41, 2, '2026-09-22 09:21:00');
INSERT INTO public.stock_movements VALUES (92, 11, 13, 1, 'sale', -3, 430, 'Sale INV-20260922-0005', 'sale', 42, 2, '2026-09-22 09:36:00');
INSERT INTO public.stock_movements VALUES (93, 12, 14, 1, 'sale', -1, 198, 'Sale INV-20260922-0005', 'sale', 42, 2, '2026-09-22 09:36:00');
INSERT INTO public.stock_movements VALUES (94, 3, 4, 1, 'sale', -1, 139, 'Sale INV-20260922-0005', 'sale', 42, 2, '2026-09-22 09:36:00');
INSERT INTO public.stock_movements VALUES (95, 4, 5, 1, 'sale', -2, 177, 'Sale INV-20260922-0006', 'sale', 43, 2, '2026-09-22 10:12:00');
INSERT INTO public.stock_movements VALUES (96, 1, 1, 1, 'sale', -7, 860, 'Sale INV-20260922-0007', 'sale', 44, 2, '2026-09-22 13:27:00');
INSERT INTO public.stock_movements VALUES (97, 18, 21, 1, 'sale', -1, 78, 'Sale INV-20260922-0007', 'sale', 44, 2, '2026-09-22 13:27:00');
INSERT INTO public.stock_movements VALUES (98, 20, 23, 1, 'sale', -1, 36, 'Sale INV-20260922-0008', 'sale', 45, 1, '2026-09-22 15:35:00');
INSERT INTO public.stock_movements VALUES (99, 10, 12, 1, 'sale', -2, 204, 'Sale INV-20260922-0008', 'sale', 45, 1, '2026-09-22 15:35:00');
INSERT INTO public.stock_movements VALUES (100, 2, 3, 1, 'sale', -3, 392, 'Sale INV-20260922-0008', 'sale', 45, 1, '2026-09-22 15:35:00');
INSERT INTO public.stock_movements VALUES (101, 2, 3, 1, 'sale', -3, 389, 'Sale INV-20260923-0001', 'sale', 46, 2, '2026-09-23 06:42:00');
INSERT INTO public.stock_movements VALUES (102, 12, 14, 1, 'sale', -2, 196, 'Sale INV-20260923-0001', 'sale', 46, 2, '2026-09-23 06:42:00');
INSERT INTO public.stock_movements VALUES (103, 7, 9, 1, 'sale', -2, 247, 'Sale INV-20260923-0002', 'sale', 47, 2, '2026-09-23 10:49:00');
INSERT INTO public.stock_movements VALUES (104, 6, 8, 1, 'sale', -1, 143, 'Sale INV-20260923-0002', 'sale', 47, 2, '2026-09-23 10:49:00');
INSERT INTO public.stock_movements VALUES (105, 1, 1, 1, 'sale', -7, 853, 'Sale INV-20260923-0002', 'sale', 47, 2, '2026-09-23 10:49:00');
INSERT INTO public.stock_movements VALUES (106, 3, 4, 1, 'sale', -1, 138, 'Sale INV-20260923-0003', 'sale', 48, 2, '2026-09-23 11:04:00');
INSERT INTO public.stock_movements VALUES (107, 11, 13, 1, 'sale', -3, 427, 'Sale INV-20260923-0003', 'sale', 48, 2, '2026-09-23 11:04:00');
INSERT INTO public.stock_movements VALUES (108, 9, 11, 1, 'sale', -4, 517, 'Sale INV-20260923-0003', 'sale', 48, 2, '2026-09-23 11:04:00');
INSERT INTO public.stock_movements VALUES (109, 19, 22, 1, 'sale', -1, 64, 'Sale INV-20260923-0004', 'sale', 49, 2, '2026-09-23 11:15:00');
INSERT INTO public.stock_movements VALUES (110, 10, 12, 1, 'sale', -2, 202, 'Sale INV-20260923-0005', 'sale', 50, 2, '2026-09-23 13:30:00');
INSERT INTO public.stock_movements VALUES (111, 4, 5, 1, 'sale', -2, 175, 'Sale INV-20260923-0006', 'sale', 51, 2, '2026-09-23 14:27:00');
INSERT INTO public.stock_movements VALUES (112, 15, 17, 1, 'sale', -1, 84, 'Sale INV-20260923-0006', 'sale', 51, 2, '2026-09-23 14:27:00');
INSERT INTO public.stock_movements VALUES (113, 17, 19, 1, 'sale', -1, 133, 'Sale INV-20260923-0006', 'sale', 51, 2, '2026-09-23 14:27:00');
INSERT INTO public.stock_movements VALUES (114, 14, 16, 1, 'sale', -1, 160, 'Sale INV-20260923-0007', 'sale', 52, 2, '2026-09-23 15:23:00');
INSERT INTO public.stock_movements VALUES (115, 5, 7, 1, 'sale', -1, 163, 'Sale INV-20260923-0007', 'sale', 52, 2, '2026-09-23 15:23:00');
INSERT INTO public.stock_movements VALUES (116, 20, 23, 1, 'sale', -1, 35, 'Sale INV-20260923-0007', 'sale', 52, 2, '2026-09-23 15:23:00');
INSERT INTO public.stock_movements VALUES (117, 17, 19, 1, 'sale', -1, 132, 'Sale INV-20260924-0001', 'sale', 53, 2, '2026-09-24 04:19:00');
INSERT INTO public.stock_movements VALUES (118, 15, 17, 1, 'sale', -1, 83, 'Sale INV-20260924-0001', 'sale', 53, 2, '2026-09-24 04:19:00');
INSERT INTO public.stock_movements VALUES (119, 16, 18, 1, 'sale', -1, 59, 'Sale INV-20260924-0001', 'sale', 53, 2, '2026-09-24 04:19:00');
INSERT INTO public.stock_movements VALUES (120, 4, 5, 1, 'sale', -2, 173, 'Sale INV-20260924-0002', 'sale', 54, 2, '2026-09-24 06:49:00');
INSERT INTO public.stock_movements VALUES (121, 6, 8, 1, 'sale', -1, 142, 'Sale INV-20260924-0002', 'sale', 54, 2, '2026-09-24 06:49:00');
INSERT INTO public.stock_movements VALUES (122, 3, 4, 1, 'sale', -1, 137, 'Sale INV-20260924-0002', 'sale', 54, 2, '2026-09-24 06:49:00');
INSERT INTO public.stock_movements VALUES (123, 20, 23, 1, 'sale', -1, 34, 'Sale INV-20260924-0003', 'sale', 55, 2, '2026-09-24 07:06:00');
INSERT INTO public.stock_movements VALUES (124, 1, 1, 1, 'sale', -7, 846, 'Sale INV-20260924-0003', 'sale', 55, 2, '2026-09-24 07:06:00');
INSERT INTO public.stock_movements VALUES (125, 14, 16, 1, 'sale', -1, 159, 'Sale INV-20260924-0003', 'sale', 55, 2, '2026-09-24 07:06:00');
INSERT INTO public.stock_movements VALUES (126, 5, 7, 1, 'sale', -1, 162, 'Sale INV-20260924-0004', 'sale', 56, 2, '2026-09-24 07:44:00');
INSERT INTO public.stock_movements VALUES (127, 10, 12, 1, 'sale', -2, 200, 'Sale INV-20260924-0004', 'sale', 56, 2, '2026-09-24 07:44:00');
INSERT INTO public.stock_movements VALUES (128, 2, 3, 1, 'sale', -3, 386, 'Sale INV-20260924-0004', 'sale', 56, 2, '2026-09-24 07:44:00');
INSERT INTO public.stock_movements VALUES (129, 11, 13, 1, 'sale', -3, 424, 'Sale INV-20260924-0005', 'sale', 57, 2, '2026-09-24 10:28:00');
INSERT INTO public.stock_movements VALUES (130, 18, 21, 1, 'sale', -1, 77, 'Sale INV-20260924-0005', 'sale', 57, 2, '2026-09-24 10:28:00');
INSERT INTO public.stock_movements VALUES (131, 12, 14, 1, 'sale', -2, 194, 'Sale INV-20260924-0006', 'sale', 58, 2, '2026-09-24 14:06:00');
INSERT INTO public.stock_movements VALUES (132, 9, 11, 1, 'sale', -4, 513, 'Sale INV-20260924-0006', 'sale', 58, 2, '2026-09-24 14:06:00');
INSERT INTO public.stock_movements VALUES (133, 7, 9, 1, 'sale', -2, 245, 'Sale INV-20260924-0006', 'sale', 58, 2, '2026-09-24 14:06:00');
INSERT INTO public.stock_movements VALUES (134, 4, 5, 1, 'sale', -1, 172, 'Sale INV-20260925-0001', 'sale', 59, 2, '2026-09-25 05:28:00');
INSERT INTO public.stock_movements VALUES (135, 5, 7, 1, 'sale', -1, 161, 'Sale INV-20260925-0002', 'sale', 60, 2, '2026-09-25 08:24:00');
INSERT INTO public.stock_movements VALUES (136, 1, 1, 1, 'sale', -7, 839, 'Sale INV-20260925-0002', 'sale', 60, 2, '2026-09-25 08:24:00');
INSERT INTO public.stock_movements VALUES (137, 11, 13, 1, 'sale', -3, 421, 'Sale INV-20260925-0003', 'sale', 61, 2, '2026-09-25 09:01:00');
INSERT INTO public.stock_movements VALUES (138, 12, 14, 1, 'sale', -1, 193, 'Sale INV-20260925-0004', 'sale', 62, 2, '2026-09-25 09:44:00');
INSERT INTO public.stock_movements VALUES (139, 7, 9, 1, 'sale', -2, 243, 'Sale INV-20260925-0004', 'sale', 62, 2, '2026-09-25 09:44:00');
INSERT INTO public.stock_movements VALUES (140, 16, 18, 1, 'sale', -1, 58, 'Sale INV-20260925-0004', 'sale', 62, 2, '2026-09-25 09:44:00');
INSERT INTO public.stock_movements VALUES (141, 3, 4, 1, 'sale', -1, 136, 'Sale INV-20260925-0005', 'sale', 63, 2, '2026-09-25 11:23:00');
INSERT INTO public.stock_movements VALUES (142, 10, 12, 1, 'sale', -2, 198, 'Sale INV-20260925-0006', 'sale', 64, 2, '2026-09-25 11:25:00');
INSERT INTO public.stock_movements VALUES (143, 17, 19, 1, 'sale', -1, 131, 'Sale INV-20260925-0007', 'sale', 65, 2, '2026-09-25 11:56:00');
INSERT INTO public.stock_movements VALUES (144, 14, 16, 1, 'sale', -1, 158, 'Sale INV-20260925-0007', 'sale', 65, 2, '2026-09-25 11:56:00');
INSERT INTO public.stock_movements VALUES (145, 15, 17, 1, 'sale', -1, 82, 'Sale INV-20260925-0007', 'sale', 65, 2, '2026-09-25 11:56:00');
INSERT INTO public.stock_movements VALUES (146, 6, 8, 1, 'sale', -1, 141, 'Sale INV-20260925-0008', 'sale', 66, 2, '2026-09-25 12:38:00');
INSERT INTO public.stock_movements VALUES (147, 19, 22, 1, 'sale', -1, 63, 'Sale INV-20260925-0009', 'sale', 67, 2, '2026-09-25 12:49:00');
INSERT INTO public.stock_movements VALUES (148, 9, 11, 1, 'sale', -4, 509, 'Sale INV-20260925-0010', 'sale', 68, 2, '2026-09-25 13:39:00');
INSERT INTO public.stock_movements VALUES (149, 2, 3, 1, 'sale', -3, 383, 'Sale INV-20260925-0011', 'sale', 69, 2, '2026-09-25 15:47:00');
INSERT INTO public.stock_movements VALUES (150, 10, 12, 1, 'sale', -2, 196, 'Sale INV-20260926-0001', 'sale', 70, 2, '2026-09-26 04:12:00');
INSERT INTO public.stock_movements VALUES (151, 16, 18, 1, 'sale', -1, 57, 'Sale INV-20260926-0002', 'sale', 71, 2, '2026-09-26 05:15:00');
INSERT INTO public.stock_movements VALUES (152, 12, 14, 1, 'sale', -1, 192, 'Sale INV-20260926-0002', 'sale', 71, 2, '2026-09-26 05:15:00');
INSERT INTO public.stock_movements VALUES (153, 1, 1, 1, 'sale', -6, 833, 'Sale INV-20260926-0002', 'sale', 71, 2, '2026-09-26 05:15:00');
INSERT INTO public.stock_movements VALUES (154, 9, 11, 1, 'sale', -3, 506, 'Sale INV-20260926-0003', 'sale', 72, 2, '2026-09-26 05:27:00');
INSERT INTO public.stock_movements VALUES (155, 3, 4, 1, 'sale', -1, 135, 'Sale INV-20260926-0003', 'sale', 72, 2, '2026-09-26 05:27:00');
INSERT INTO public.stock_movements VALUES (156, 5, 7, 1, 'sale', -1, 160, 'Sale INV-20260926-0004', 'sale', 73, 2, '2026-09-26 06:40:00');
INSERT INTO public.stock_movements VALUES (157, 11, 13, 1, 'sale', -2, 419, 'Sale INV-20260926-0005', 'sale', 74, 2, '2026-09-26 07:57:00');
INSERT INTO public.stock_movements VALUES (158, 18, 21, 1, 'sale', -1, 76, 'Sale INV-20260926-0006', 'sale', 75, 1, '2026-09-26 08:18:00');
INSERT INTO public.stock_movements VALUES (159, 14, 16, 1, 'sale', -1, 157, 'Sale INV-20260926-0007', 'sale', 76, 2, '2026-09-26 09:12:00');
INSERT INTO public.stock_movements VALUES (160, 17, 19, 1, 'sale', -1, 130, 'Sale INV-20260926-0007', 'sale', 76, 2, '2026-09-26 09:12:00');
INSERT INTO public.stock_movements VALUES (161, 4, 5, 1, 'sale', -1, 171, 'Sale INV-20260926-0007', 'sale', 76, 2, '2026-09-26 09:12:00');
INSERT INTO public.stock_movements VALUES (162, 6, 8, 1, 'sale', -1, 140, 'Sale INV-20260926-0008', 'sale', 77, 2, '2026-09-26 12:55:00');
INSERT INTO public.stock_movements VALUES (163, 7, 9, 1, 'sale', -2, 241, 'Sale INV-20260926-0009', 'sale', 78, 2, '2026-09-26 13:26:00');
INSERT INTO public.stock_movements VALUES (164, 2, 3, 1, 'sale', -2, 381, 'Sale INV-20260926-0010', 'sale', 79, 2, '2026-09-26 14:40:00');
INSERT INTO public.stock_movements VALUES (165, 15, 17, 1, 'sale', -1, 81, 'Sale INV-20260927-0001', 'sale', 80, 2, '2026-09-27 04:52:00');
INSERT INTO public.stock_movements VALUES (166, 17, 19, 1, 'sale', -1, 129, 'Sale INV-20260927-0002', 'sale', 81, 2, '2026-09-27 04:55:00');
INSERT INTO public.stock_movements VALUES (167, 11, 13, 1, 'sale', -2, 417, 'Sale INV-20260927-0002', 'sale', 81, 2, '2026-09-27 04:55:00');
INSERT INTO public.stock_movements VALUES (168, 5, 7, 1, 'sale', -1, 159, 'Sale INV-20260927-0002', 'sale', 81, 2, '2026-09-27 04:55:00');
INSERT INTO public.stock_movements VALUES (169, 13, 15, 1, 'sale', -1, 21, 'Sale INV-20260927-0003', 'sale', 82, 2, '2026-09-27 08:44:00');
INSERT INTO public.stock_movements VALUES (170, 18, 21, 1, 'sale', -1, 75, 'Sale INV-20260927-0003', 'sale', 82, 2, '2026-09-27 08:44:00');
INSERT INTO public.stock_movements VALUES (171, 3, 4, 1, 'sale', -1, 134, 'Sale INV-20260927-0003', 'sale', 82, 2, '2026-09-27 08:44:00');
INSERT INTO public.stock_movements VALUES (172, 9, 11, 1, 'sale', -3, 503, 'Sale INV-20260927-0004', 'sale', 83, 2, '2026-09-27 09:37:00');
INSERT INTO public.stock_movements VALUES (173, 1, 1, 1, 'sale', -5, 828, 'Sale INV-20260927-0005', 'sale', 84, 2, '2026-09-27 11:45:00');
INSERT INTO public.stock_movements VALUES (174, 7, 9, 1, 'sale', -2, 239, 'Sale INV-20260927-0006', 'sale', 85, 2, '2026-09-27 12:01:00');
INSERT INTO public.stock_movements VALUES (175, 2, 3, 1, 'sale', -2, 379, 'Sale INV-20260927-0007', 'sale', 86, 2, '2026-09-27 12:46:00');
INSERT INTO public.stock_movements VALUES (176, 14, 16, 1, 'sale', -1, 156, 'Sale INV-20260927-0007', 'sale', 86, 2, '2026-09-27 12:46:00');
INSERT INTO public.stock_movements VALUES (177, 10, 12, 1, 'sale', -1, 195, 'Sale INV-20260927-0007', 'sale', 86, 2, '2026-09-27 12:46:00');
INSERT INTO public.stock_movements VALUES (178, 4, 5, 1, 'sale', -1, 170, 'Sale INV-20260927-0008', 'sale', 87, 2, '2026-09-27 13:50:00');
INSERT INTO public.stock_movements VALUES (179, 19, 22, 1, 'sale', -1, 62, 'Sale INV-20260927-0008', 'sale', 87, 2, '2026-09-27 13:50:00');
INSERT INTO public.stock_movements VALUES (180, 12, 14, 1, 'sale', -1, 191, 'Sale INV-20260927-0009', 'sale', 88, 1, '2026-09-27 15:30:00');
INSERT INTO public.stock_movements VALUES (181, 10, 12, 1, 'sale', -2, 193, 'Sale INV-20260928-0001', 'sale', 89, 2, '2026-09-28 04:37:00');
INSERT INTO public.stock_movements VALUES (182, 18, 21, 1, 'sale', -1, 74, 'Sale INV-20260928-0001', 'sale', 89, 2, '2026-09-28 04:37:00');
INSERT INTO public.stock_movements VALUES (183, 9, 11, 1, 'sale', -4, 499, 'Sale INV-20260928-0001', 'sale', 89, 2, '2026-09-28 04:37:00');
INSERT INTO public.stock_movements VALUES (184, 20, 23, 1, 'sale', -1, 33, 'Sale INV-20260928-0002', 'sale', 90, 2, '2026-09-28 05:42:00');
INSERT INTO public.stock_movements VALUES (185, 17, 19, 1, 'sale', -1, 128, 'Sale INV-20260928-0002', 'sale', 90, 2, '2026-09-28 05:42:00');
INSERT INTO public.stock_movements VALUES (186, 5, 7, 1, 'sale', -1, 158, 'Sale INV-20260928-0003', 'sale', 91, 2, '2026-09-28 06:32:00');
INSERT INTO public.stock_movements VALUES (187, 2, 3, 1, 'sale', -3, 376, 'Sale INV-20260928-0003', 'sale', 91, 2, '2026-09-28 06:32:00');
INSERT INTO public.stock_movements VALUES (188, 12, 14, 1, 'sale', -1, 190, 'Sale INV-20260928-0003', 'sale', 91, 2, '2026-09-28 06:32:00');
INSERT INTO public.stock_movements VALUES (189, 14, 16, 1, 'sale', -1, 155, 'Sale INV-20260928-0004', 'sale', 92, 2, '2026-09-28 07:59:00');
INSERT INTO public.stock_movements VALUES (190, 15, 17, 1, 'sale', -1, 80, 'Sale INV-20260928-0004', 'sale', 92, 2, '2026-09-28 07:59:00');
INSERT INTO public.stock_movements VALUES (191, 11, 13, 1, 'sale', -3, 414, 'Sale INV-20260928-0004', 'sale', 92, 2, '2026-09-28 07:59:00');
INSERT INTO public.stock_movements VALUES (192, 6, 8, 1, 'sale', -1, 139, 'Sale INV-20260928-0005', 'sale', 93, 2, '2026-09-28 08:49:00');
INSERT INTO public.stock_movements VALUES (193, 4, 5, 1, 'sale', -1, 169, 'Sale INV-20260928-0006', 'sale', 94, 2, '2026-09-28 10:35:00');
INSERT INTO public.stock_movements VALUES (194, 7, 9, 1, 'sale', -2, 237, 'Sale INV-20260928-0006', 'sale', 94, 2, '2026-09-28 10:35:00');
INSERT INTO public.stock_movements VALUES (195, 3, 4, 1, 'sale', -2, 132, 'Sale INV-20260928-0006', 'sale', 94, 2, '2026-09-28 10:35:00');
INSERT INTO public.stock_movements VALUES (196, 16, 18, 1, 'sale', -1, 56, 'Sale INV-20260928-0007', 'sale', 95, 2, '2026-09-28 11:46:00');
INSERT INTO public.stock_movements VALUES (197, 1, 1, 1, 'sale', -7, 821, 'Sale INV-20260928-0007', 'sale', 95, 2, '2026-09-28 11:46:00');
INSERT INTO public.stock_movements VALUES (198, 13, 15, 1, 'sale', -1, 20, 'Sale INV-20260928-0007', 'sale', 95, 2, '2026-09-28 11:46:00');
INSERT INTO public.stock_movements VALUES (199, 4, 5, 1, 'sale', -1, 168, 'Sale INV-20260929-0001', 'sale', 96, 1, '2026-09-29 04:22:00');
INSERT INTO public.stock_movements VALUES (200, 11, 13, 1, 'sale', -3, 411, 'Sale INV-20260929-0001', 'sale', 96, 1, '2026-09-29 04:22:00');
INSERT INTO public.stock_movements VALUES (201, 3, 4, 1, 'sale', -2, 130, 'Sale INV-20260929-0002', 'sale', 97, 2, '2026-09-29 05:15:00');
INSERT INTO public.stock_movements VALUES (202, 7, 9, 1, 'sale', -2, 235, 'Sale INV-20260929-0003', 'sale', 98, 2, '2026-09-29 05:49:00');
INSERT INTO public.stock_movements VALUES (203, 2, 3, 1, 'sale', -3, 373, 'Sale INV-20260929-0003', 'sale', 98, 2, '2026-09-29 05:49:00');
INSERT INTO public.stock_movements VALUES (204, 14, 16, 1, 'sale', -1, 154, 'Sale INV-20260929-0003', 'sale', 98, 2, '2026-09-29 05:49:00');
INSERT INTO public.stock_movements VALUES (205, 20, 23, 1, 'sale', -1, 32, 'Sale INV-20260929-0004', 'sale', 99, 2, '2026-09-29 06:54:00');
INSERT INTO public.stock_movements VALUES (206, 1, 1, 1, 'sale', -7, 814, 'Sale INV-20260929-0005', 'sale', 100, 2, '2026-09-29 08:21:00');
INSERT INTO public.stock_movements VALUES (207, 10, 12, 1, 'sale', -2, 191, 'Sale INV-20260929-0005', 'sale', 100, 2, '2026-09-29 08:21:00');
INSERT INTO public.stock_movements VALUES (208, 6, 8, 1, 'sale', -1, 138, 'Sale INV-20260929-0005', 'sale', 100, 2, '2026-09-29 08:21:00');
INSERT INTO public.stock_movements VALUES (209, 17, 19, 1, 'sale', -1, 127, 'Sale INV-20260929-0006', 'sale', 101, 2, '2026-09-29 10:07:00');
INSERT INTO public.stock_movements VALUES (210, 19, 22, 1, 'sale', -1, 61, 'Sale INV-20260929-0006', 'sale', 101, 2, '2026-09-29 10:07:00');
INSERT INTO public.stock_movements VALUES (211, 5, 7, 1, 'sale', -1, 157, 'Sale INV-20260929-0007', 'sale', 102, 2, '2026-09-29 12:29:00');
INSERT INTO public.stock_movements VALUES (212, 9, 11, 1, 'sale', -4, 495, 'Sale INV-20260929-0008', 'sale', 103, 2, '2026-09-29 15:46:00');
INSERT INTO public.stock_movements VALUES (213, 12, 14, 1, 'sale', -1, 189, 'Sale INV-20260929-0008', 'sale', 103, 2, '2026-09-29 15:46:00');
INSERT INTO public.stock_movements VALUES (214, 16, 18, 1, 'sale', -1, 55, 'Sale INV-20260929-0008', 'sale', 103, 2, '2026-09-29 15:46:00');
INSERT INTO public.stock_movements VALUES (215, 6, 8, 1, 'sale', -1, 137, 'Sale INV-20260930-0001', 'sale', 104, 2, '2026-09-30 05:50:00');
INSERT INTO public.stock_movements VALUES (216, 19, 22, 1, 'sale', -1, 60, 'Sale INV-20260930-0001', 'sale', 104, 2, '2026-09-30 05:50:00');
INSERT INTO public.stock_movements VALUES (217, 2, 3, 1, 'sale', -3, 370, 'Sale INV-20260930-0002', 'sale', 105, 2, '2026-09-30 05:58:00');
INSERT INTO public.stock_movements VALUES (218, 12, 14, 1, 'sale', -2, 187, 'Sale INV-20260930-0003', 'sale', 106, 2, '2026-09-30 06:24:00');
INSERT INTO public.stock_movements VALUES (219, 18, 21, 1, 'sale', -1, 73, 'Sale INV-20260930-0004', 'sale', 107, 2, '2026-09-30 09:02:00');
INSERT INTO public.stock_movements VALUES (220, 10, 12, 1, 'sale', -2, 189, 'Sale INV-20260930-0004', 'sale', 107, 2, '2026-09-30 09:02:00');
INSERT INTO public.stock_movements VALUES (221, 4, 5, 1, 'sale', -1, 167, 'Sale INV-20260930-0004', 'sale', 107, 2, '2026-09-30 09:02:00');
INSERT INTO public.stock_movements VALUES (222, 3, 4, 1, 'sale', -1, 129, 'Sale INV-20260930-0005', 'sale', 108, 2, '2026-09-30 11:45:00');
INSERT INTO public.stock_movements VALUES (223, 17, 19, 1, 'sale', -1, 126, 'Sale INV-20260930-0006', 'sale', 109, 2, '2026-09-30 13:03:00');
INSERT INTO public.stock_movements VALUES (224, 7, 9, 1, 'sale', -2, 233, 'Sale INV-20260930-0006', 'sale', 109, 2, '2026-09-30 13:03:00');
INSERT INTO public.stock_movements VALUES (225, 14, 16, 1, 'sale', -1, 153, 'Sale INV-20260930-0007', 'sale', 110, 2, '2026-09-30 13:30:00');
INSERT INTO public.stock_movements VALUES (226, 5, 7, 1, 'sale', -1, 156, 'Sale INV-20260930-0007', 'sale', 110, 2, '2026-09-30 13:30:00');
INSERT INTO public.stock_movements VALUES (227, 20, 23, 1, 'sale', -1, 31, 'Sale INV-20260930-0007', 'sale', 110, 2, '2026-09-30 13:30:00');
INSERT INTO public.stock_movements VALUES (228, 1, 1, 1, 'sale', -7, 807, 'Sale INV-20260930-0008', 'sale', 111, 2, '2026-09-30 14:24:00');
INSERT INTO public.stock_movements VALUES (229, 9, 11, 1, 'sale', -4, 491, 'Sale INV-20260930-0008', 'sale', 111, 2, '2026-09-30 14:24:00');
INSERT INTO public.stock_movements VALUES (230, 15, 17, 1, 'sale', -1, 79, 'Sale INV-20260930-0009', 'sale', 112, 1, '2026-09-30 15:04:00');
INSERT INTO public.stock_movements VALUES (231, 11, 13, 1, 'sale', -3, 408, 'Sale INV-20260930-0009', 'sale', 112, 1, '2026-09-30 15:04:00');
INSERT INTO public.stock_movements VALUES (232, 6, 8, 1, 'sale', -1, 136, 'Sale INV-20261001-0001', 'sale', 113, 1, '2026-10-01 06:58:00');
INSERT INTO public.stock_movements VALUES (233, 15, 17, 1, 'sale', -1, 78, 'Sale INV-20261001-0001', 'sale', 113, 1, '2026-10-01 06:58:00');
INSERT INTO public.stock_movements VALUES (234, 7, 9, 1, 'sale', -2, 231, 'Sale INV-20261001-0002', 'sale', 114, 2, '2026-10-01 09:29:00');
INSERT INTO public.stock_movements VALUES (235, 2, 3, 1, 'sale', -3, 367, 'Sale INV-20261001-0003', 'sale', 115, 2, '2026-10-01 10:30:00');
INSERT INTO public.stock_movements VALUES (236, 13, 15, 1, 'sale', -1, 19, 'Sale INV-20261001-0003', 'sale', 115, 2, '2026-10-01 10:30:00');
INSERT INTO public.stock_movements VALUES (237, 18, 21, 1, 'sale', -1, 72, 'Sale INV-20261001-0004', 'sale', 116, 2, '2026-10-01 11:16:00');
INSERT INTO public.stock_movements VALUES (238, 4, 5, 1, 'sale', -2, 165, 'Sale INV-20261001-0004', 'sale', 116, 2, '2026-10-01 11:16:00');
INSERT INTO public.stock_movements VALUES (239, 5, 7, 1, 'sale', -1, 155, 'Sale INV-20261001-0004', 'sale', 116, 2, '2026-10-01 11:16:00');
INSERT INTO public.stock_movements VALUES (240, 14, 16, 1, 'sale', -1, 152, 'Sale INV-20261001-0005', 'sale', 117, 2, '2026-10-01 11:42:00');
INSERT INTO public.stock_movements VALUES (241, 20, 23, 1, 'sale', -1, 30, 'Sale INV-20261001-0006', 'sale', 118, 2, '2026-10-01 11:49:00');
INSERT INTO public.stock_movements VALUES (242, 9, 11, 1, 'sale', -4, 487, 'Sale INV-20261001-0006', 'sale', 118, 2, '2026-10-01 11:49:00');
INSERT INTO public.stock_movements VALUES (243, 3, 4, 1, 'sale', -1, 128, 'Sale INV-20261001-0007', 'sale', 119, 2, '2026-10-01 12:58:00');
INSERT INTO public.stock_movements VALUES (244, 12, 14, 1, 'sale', -1, 186, 'Sale INV-20261001-0007', 'sale', 119, 2, '2026-10-01 12:58:00');
INSERT INTO public.stock_movements VALUES (245, 1, 1, 1, 'sale', -7, 800, 'Sale INV-20261001-0007', 'sale', 119, 2, '2026-10-01 12:58:00');
INSERT INTO public.stock_movements VALUES (246, 10, 12, 1, 'sale', -2, 187, 'Sale INV-20261001-0008', 'sale', 120, 2, '2026-10-01 13:27:00');
INSERT INTO public.stock_movements VALUES (247, 11, 13, 1, 'sale', -3, 405, 'Sale INV-20261001-0009', 'sale', 121, 2, '2026-10-01 14:02:00');
INSERT INTO public.stock_movements VALUES (248, 17, 19, 1, 'sale', -1, 125, 'Sale INV-20261001-0010', 'sale', 122, 2, '2026-10-01 14:10:00');
INSERT INTO public.stock_movements VALUES (249, 2, 3, 1, 'sale', -3, 364, 'Sale INV-20261002-0001', 'sale', 123, 2, '2026-10-02 04:53:00');
INSERT INTO public.stock_movements VALUES (250, 7, 9, 1, 'sale', -2, 229, 'Sale INV-20261002-0002', 'sale', 124, 2, '2026-10-02 05:33:00');
INSERT INTO public.stock_movements VALUES (251, 14, 16, 1, 'sale', -1, 151, 'Sale INV-20261002-0003', 'sale', 125, 2, '2026-10-02 05:57:00');
INSERT INTO public.stock_movements VALUES (252, 5, 7, 1, 'sale', -1, 154, 'Sale INV-20261002-0003', 'sale', 125, 2, '2026-10-02 05:57:00');
INSERT INTO public.stock_movements VALUES (253, 10, 12, 1, 'sale', -2, 185, 'Sale INV-20261002-0004', 'sale', 126, 2, '2026-10-02 08:54:00');
INSERT INTO public.stock_movements VALUES (254, 12, 14, 1, 'sale', -1, 185, 'Sale INV-20261002-0005', 'sale', 127, 2, '2026-10-02 10:02:00');
INSERT INTO public.stock_movements VALUES (255, 9, 11, 1, 'sale', -4, 483, 'Sale INV-20261002-0005', 'sale', 127, 2, '2026-10-02 10:02:00');
INSERT INTO public.stock_movements VALUES (256, 4, 5, 1, 'sale', -1, 164, 'Sale INV-20261002-0005', 'sale', 127, 2, '2026-10-02 10:02:00');
INSERT INTO public.stock_movements VALUES (257, 17, 19, 1, 'sale', -1, 124, 'Sale INV-20261002-0006', 'sale', 128, 2, '2026-10-02 10:18:00');
INSERT INTO public.stock_movements VALUES (258, 16, 18, 1, 'sale', -1, 54, 'Sale INV-20261002-0007', 'sale', 129, 2, '2026-10-02 11:33:00');
INSERT INTO public.stock_movements VALUES (259, 3, 4, 1, 'sale', -2, 126, 'Sale INV-20261002-0007', 'sale', 129, 2, '2026-10-02 11:33:00');
INSERT INTO public.stock_movements VALUES (260, 15, 17, 1, 'sale', -1, 77, 'Sale INV-20261002-0008', 'sale', 130, 2, '2026-10-02 13:39:00');
INSERT INTO public.stock_movements VALUES (261, 1, 1, 1, 'sale', -7, 793, 'Sale INV-20261002-0009', 'sale', 131, 1, '2026-10-02 14:23:00');
INSERT INTO public.stock_movements VALUES (262, 11, 13, 1, 'sale', -3, 402, 'Sale INV-20261002-0010', 'sale', 132, 2, '2026-10-02 15:12:00');
INSERT INTO public.stock_movements VALUES (263, 20, 23, 1, 'sale', -1, 29, 'Sale INV-20261002-0011', 'sale', 133, 2, '2026-10-02 15:59:00');
INSERT INTO public.stock_movements VALUES (264, 6, 8, 1, 'sale', -1, 135, 'Sale INV-20261002-0011', 'sale', 133, 2, '2026-10-02 15:59:00');
INSERT INTO public.stock_movements VALUES (265, 2, 3, 1, 'sale', -2, 362, 'Sale INV-20261003-0001', 'sale', 134, 2, '2026-10-03 05:57:00');
INSERT INTO public.stock_movements VALUES (266, 5, 7, 1, 'sale', -1, 153, 'Sale INV-20261003-0001', 'sale', 134, 2, '2026-10-03 05:57:00');
INSERT INTO public.stock_movements VALUES (267, 10, 12, 1, 'sale', -2, 183, 'Sale INV-20261003-0002', 'sale', 135, 2, '2026-10-03 06:29:00');
INSERT INTO public.stock_movements VALUES (268, 7, 9, 1, 'sale', -2, 227, 'Sale INV-20261003-0003', 'sale', 136, 2, '2026-10-03 07:01:00');
INSERT INTO public.stock_movements VALUES (269, 17, 19, 1, 'sale', -1, 123, 'Sale INV-20261003-0004', 'sale', 137, 2, '2026-10-03 07:46:00');
INSERT INTO public.stock_movements VALUES (270, 4, 5, 1, 'sale', -2, 162, 'Sale INV-20261003-0004', 'sale', 137, 2, '2026-10-03 07:46:00');
INSERT INTO public.stock_movements VALUES (271, 20, 23, 1, 'sale', -1, 28, 'Sale INV-20261003-0005', 'sale', 138, 2, '2026-10-03 09:20:00');
INSERT INTO public.stock_movements VALUES (272, 14, 16, 1, 'sale', -1, 150, 'Sale INV-20261003-0006', 'sale', 139, 2, '2026-10-03 09:57:00');
INSERT INTO public.stock_movements VALUES (273, 1, 1, 1, 'sale', -6, 787, 'Sale INV-20261003-0007', 'sale', 140, 2, '2026-10-03 14:03:00');
INSERT INTO public.stock_movements VALUES (274, 6, 8, 1, 'sale', -1, 134, 'Sale INV-20261003-0007', 'sale', 140, 2, '2026-10-03 14:03:00');
INSERT INTO public.stock_movements VALUES (275, 11, 13, 1, 'sale', -2, 400, 'Sale INV-20261003-0007', 'sale', 140, 2, '2026-10-03 14:03:00');
INSERT INTO public.stock_movements VALUES (276, 3, 4, 1, 'sale', -1, 125, 'Sale INV-20261003-0008', 'sale', 141, 2, '2026-10-03 15:37:00');
INSERT INTO public.stock_movements VALUES (277, 9, 11, 1, 'sale', -3, 480, 'Sale INV-20261003-0009', 'sale', 142, 2, '2026-10-03 15:46:00');
INSERT INTO public.stock_movements VALUES (278, 18, 21, 1, 'sale', -1, 71, 'Sale INV-20261003-0009', 'sale', 142, 2, '2026-10-03 15:46:00');
INSERT INTO public.stock_movements VALUES (279, 12, 14, 1, 'sale', -2, 183, 'Sale INV-20261003-0009', 'sale', 142, 2, '2026-10-03 15:46:00');
INSERT INTO public.stock_movements VALUES (280, 18, 21, 1, 'sale', -1, 70, 'Sale INV-20261004-0001', 'sale', 143, 2, '2026-10-04 05:07:00');
INSERT INTO public.stock_movements VALUES (281, 13, 15, 1, 'sale', -1, 18, 'Sale INV-20261004-0001', 'sale', 143, 2, '2026-10-04 05:07:00');
INSERT INTO public.stock_movements VALUES (282, 1, 1, 1, 'sale', -6, 781, 'Sale INV-20261004-0002', 'sale', 144, 2, '2026-10-04 06:10:00');
INSERT INTO public.stock_movements VALUES (283, 10, 12, 1, 'sale', -2, 181, 'Sale INV-20261004-0002', 'sale', 144, 2, '2026-10-04 06:10:00');
INSERT INTO public.stock_movements VALUES (284, 6, 8, 1, 'sale', -1, 133, 'Sale INV-20261004-0003', 'sale', 145, 2, '2026-10-04 06:12:00');
INSERT INTO public.stock_movements VALUES (285, 4, 5, 1, 'sale', -1, 161, 'Sale INV-20261004-0003', 'sale', 145, 2, '2026-10-04 06:12:00');
INSERT INTO public.stock_movements VALUES (286, 15, 17, 1, 'sale', -1, 76, 'Sale INV-20261004-0003', 'sale', 145, 2, '2026-10-04 06:12:00');
INSERT INTO public.stock_movements VALUES (287, 7, 9, 1, 'sale', -1, 226, 'Sale INV-20261004-0004', 'sale', 146, 2, '2026-10-04 06:38:00');
INSERT INTO public.stock_movements VALUES (288, 9, 11, 1, 'sale', -3, 477, 'Sale INV-20261004-0005', 'sale', 147, 2, '2026-10-04 07:39:00');
INSERT INTO public.stock_movements VALUES (289, 12, 14, 1, 'sale', -1, 182, 'Sale INV-20261004-0006', 'sale', 148, 2, '2026-10-04 08:49:00');
INSERT INTO public.stock_movements VALUES (290, 2, 3, 1, 'sale', -2, 360, 'Sale INV-20261004-0006', 'sale', 148, 2, '2026-10-04 08:49:00');
INSERT INTO public.stock_movements VALUES (291, 5, 7, 1, 'sale', -1, 152, 'Sale INV-20261004-0007', 'sale', 149, 2, '2026-10-04 09:41:00');
INSERT INTO public.stock_movements VALUES (292, 3, 4, 1, 'sale', -1, 124, 'Sale INV-20261004-0008', 'sale', 150, 2, '2026-10-04 09:51:00');
INSERT INTO public.stock_movements VALUES (293, 14, 16, 1, 'sale', -1, 149, 'Sale INV-20261004-0009', 'sale', 151, 2, '2026-10-04 11:28:00');
INSERT INTO public.stock_movements VALUES (294, 11, 13, 1, 'sale', -3, 397, 'Sale INV-20261004-0010', 'sale', 152, 2, '2026-10-04 15:01:00');
INSERT INTO public.stock_movements VALUES (295, 7, 9, 1, 'sale', -2, 224, 'Sale INV-20261005-0001', 'sale', 153, 2, '2026-10-05 05:25:00');
INSERT INTO public.stock_movements VALUES (296, 5, 7, 1, 'sale', -1, 151, 'Sale INV-20261005-0001', 'sale', 153, 2, '2026-10-05 05:25:00');
INSERT INTO public.stock_movements VALUES (297, 12, 14, 1, 'sale', -1, 181, 'Sale INV-20261005-0002', 'sale', 154, 2, '2026-10-05 05:33:00');
INSERT INTO public.stock_movements VALUES (298, 10, 12, 1, 'sale', -2, 179, 'Sale INV-20261005-0002', 'sale', 154, 2, '2026-10-05 05:33:00');
INSERT INTO public.stock_movements VALUES (299, 4, 5, 1, 'sale', -1, 160, 'Sale INV-20261005-0002', 'sale', 154, 2, '2026-10-05 05:33:00');
INSERT INTO public.stock_movements VALUES (300, 14, 16, 1, 'sale', -1, 148, 'Sale INV-20261005-0003', 'sale', 155, 2, '2026-10-05 06:29:00');
INSERT INTO public.stock_movements VALUES (301, 15, 17, 1, 'sale', -1, 75, 'Sale INV-20261005-0003', 'sale', 155, 2, '2026-10-05 06:29:00');
INSERT INTO public.stock_movements VALUES (302, 1, 1, 1, 'sale', -7, 774, 'Sale INV-20261005-0004', 'sale', 156, 2, '2026-10-05 08:48:00');
INSERT INTO public.stock_movements VALUES (303, 16, 18, 1, 'sale', -1, 53, 'Sale INV-20261005-0004', 'sale', 156, 2, '2026-10-05 08:48:00');
INSERT INTO public.stock_movements VALUES (304, 6, 8, 1, 'sale', -1, 132, 'Sale INV-20261005-0004', 'sale', 156, 2, '2026-10-05 08:48:00');
INSERT INTO public.stock_movements VALUES (305, 17, 19, 1, 'sale', -1, 122, 'Sale INV-20261005-0005', 'sale', 157, 2, '2026-10-05 10:23:00');
INSERT INTO public.stock_movements VALUES (306, 9, 11, 1, 'sale', -4, 473, 'Sale INV-20261005-0006', 'sale', 158, 2, '2026-10-05 11:04:00');
INSERT INTO public.stock_movements VALUES (307, 2, 3, 1, 'sale', -3, 357, 'Sale INV-20261005-0007', 'sale', 159, 2, '2026-10-05 13:27:00');
INSERT INTO public.stock_movements VALUES (308, 11, 13, 1, 'sale', -3, 394, 'Sale INV-20261005-0007', 'sale', 159, 2, '2026-10-05 13:27:00');
INSERT INTO public.stock_movements VALUES (309, 3, 4, 1, 'sale', -1, 123, 'Sale INV-20261005-0008', 'sale', 160, 2, '2026-10-05 14:19:00');
INSERT INTO public.stock_movements VALUES (310, 5, 7, 1, 'sale', -1, 150, 'Sale INV-20261006-0001', 'sale', 161, 2, '2026-10-06 04:16:00');
INSERT INTO public.stock_movements VALUES (311, 7, 9, 1, 'sale', -2, 222, 'Sale INV-20261006-0001', 'sale', 161, 2, '2026-10-06 04:16:00');
INSERT INTO public.stock_movements VALUES (312, 16, 18, 1, 'sale', -1, 52, 'Sale INV-20261006-0002', 'sale', 162, 2, '2026-10-06 04:37:00');
INSERT INTO public.stock_movements VALUES (313, 12, 14, 1, 'sale', -2, 179, 'Sale INV-20261006-0002', 'sale', 162, 2, '2026-10-06 04:37:00');
INSERT INTO public.stock_movements VALUES (314, 1, 1, 1, 'sale', -7, 767, 'Sale INV-20261006-0002', 'sale', 162, 2, '2026-10-06 04:37:00');
INSERT INTO public.stock_movements VALUES (315, 19, 22, 1, 'sale', -1, 59, 'Sale INV-20261006-0003', 'sale', 163, 2, '2026-10-06 08:52:00');
INSERT INTO public.stock_movements VALUES (316, 10, 12, 1, 'sale', -2, 177, 'Sale INV-20261006-0004', 'sale', 164, 2, '2026-10-06 09:17:00');
INSERT INTO public.stock_movements VALUES (317, 11, 13, 1, 'sale', -3, 391, 'Sale INV-20261006-0004', 'sale', 164, 2, '2026-10-06 09:17:00');
INSERT INTO public.stock_movements VALUES (318, 2, 3, 1, 'sale', -3, 354, 'Sale INV-20261006-0005', 'sale', 165, 2, '2026-10-06 10:39:00');
INSERT INTO public.stock_movements VALUES (319, 15, 17, 1, 'sale', -1, 74, 'Sale INV-20261006-0006', 'sale', 166, 2, '2026-10-06 13:55:00');
INSERT INTO public.stock_movements VALUES (320, 3, 4, 1, 'sale', -1, 122, 'Sale INV-20261006-0007', 'sale', 167, 2, '2026-10-06 14:46:00');
INSERT INTO public.stock_movements VALUES (321, 4, 5, 1, 'sale', -1, 159, 'Sale INV-20261006-0007', 'sale', 167, 2, '2026-10-06 14:46:00');
INSERT INTO public.stock_movements VALUES (322, 17, 19, 1, 'sale', -1, 121, 'Sale INV-20261006-0007', 'sale', 167, 2, '2026-10-06 14:46:00');
INSERT INTO public.stock_movements VALUES (323, 14, 16, 1, 'sale', -1, 147, 'Sale INV-20261006-0008', 'sale', 168, 2, '2026-10-06 14:58:00');
INSERT INTO public.stock_movements VALUES (324, 9, 11, 1, 'sale', -4, 469, 'Sale INV-20261006-0008', 'sale', 168, 2, '2026-10-06 14:58:00');
INSERT INTO public.stock_movements VALUES (325, 6, 8, 1, 'sale', -1, 131, 'Sale INV-20261006-0009', 'sale', 169, 1, '2026-10-06 15:20:00');
INSERT INTO public.stock_movements VALUES (326, 3, 4, 1, 'sale', -1, 121, 'Sale INV-20261007-0001', 'sale', 170, 2, '2026-10-07 07:39:00');
INSERT INTO public.stock_movements VALUES (327, 4, 5, 1, 'sale', -2, 157, 'Sale INV-20261007-0001', 'sale', 170, 2, '2026-10-07 07:39:00');
INSERT INTO public.stock_movements VALUES (328, 14, 16, 1, 'sale', -2, 145, 'Sale INV-20261007-0002', 'sale', 171, 1, '2026-10-07 08:41:00');
INSERT INTO public.stock_movements VALUES (329, 2, 3, 1, 'sale', -3, 351, 'Sale INV-20261007-0002', 'sale', 171, 1, '2026-10-07 08:41:00');
INSERT INTO public.stock_movements VALUES (330, 1, 1, 1, 'sale', -7, 760, 'Sale INV-20261007-0002', 'sale', 171, 1, '2026-10-07 08:41:00');
INSERT INTO public.stock_movements VALUES (331, 18, 21, 1, 'sale', -1, 69, 'Sale INV-20261007-0003', 'sale', 172, 2, '2026-10-07 10:10:00');
INSERT INTO public.stock_movements VALUES (332, 7, 9, 1, 'sale', -2, 220, 'Sale INV-20261007-0003', 'sale', 172, 2, '2026-10-07 10:10:00');
INSERT INTO public.stock_movements VALUES (333, 10, 12, 1, 'sale', -2, 175, 'Sale INV-20261007-0004', 'sale', 173, 2, '2026-10-07 10:12:00');
INSERT INTO public.stock_movements VALUES (334, 16, 18, 1, 'sale', -1, 51, 'Sale INV-20261007-0004', 'sale', 173, 2, '2026-10-07 10:12:00');
INSERT INTO public.stock_movements VALUES (335, 19, 22, 1, 'sale', -1, 58, 'Sale INV-20261007-0004', 'sale', 173, 2, '2026-10-07 10:12:00');
INSERT INTO public.stock_movements VALUES (336, 11, 13, 1, 'sale', -3, 388, 'Sale INV-20261007-0005', 'sale', 174, 2, '2026-10-07 10:19:00');
INSERT INTO public.stock_movements VALUES (337, 9, 11, 1, 'sale', -4, 465, 'Sale INV-20261007-0005', 'sale', 174, 2, '2026-10-07 10:19:00');
INSERT INTO public.stock_movements VALUES (338, 15, 17, 1, 'sale', -1, 73, 'Sale INV-20261007-0005', 'sale', 174, 2, '2026-10-07 10:19:00');
INSERT INTO public.stock_movements VALUES (339, 5, 7, 1, 'sale', -1, 149, 'Sale INV-20261007-0006', 'sale', 175, 2, '2026-10-07 10:47:00');
INSERT INTO public.stock_movements VALUES (340, 12, 14, 1, 'sale', -1, 178, 'Sale INV-20261007-0006', 'sale', 175, 2, '2026-10-07 10:47:00');
INSERT INTO public.stock_movements VALUES (341, 6, 8, 1, 'sale', -1, 130, 'Sale INV-20261007-0007', 'sale', 176, 2, '2026-10-07 12:31:00');
INSERT INTO public.stock_movements VALUES (342, 17, 19, 1, 'sale', -1, 120, 'Sale INV-20261007-0008', 'sale', 177, 1, '2026-10-07 14:22:00');
INSERT INTO public.stock_movements VALUES (343, 4, 5, 1, 'sale', -2, 155, 'Sale INV-20261008-0001', 'sale', 178, 2, '2026-10-08 04:29:00');
INSERT INTO public.stock_movements VALUES (344, 11, 13, 1, 'sale', -3, 385, 'Sale INV-20261008-0002', 'sale', 179, 2, '2026-10-08 05:07:00');
INSERT INTO public.stock_movements VALUES (345, 9, 11, 1, 'sale', -4, 461, 'Sale INV-20261008-0003', 'sale', 180, 2, '2026-10-08 05:20:00');
INSERT INTO public.stock_movements VALUES (346, 19, 22, 1, 'sale', -1, 57, 'Sale INV-20261008-0003', 'sale', 180, 2, '2026-10-08 05:20:00');
INSERT INTO public.stock_movements VALUES (347, 6, 8, 1, 'sale', -1, 129, 'Sale INV-20261008-0004', 'sale', 181, 2, '2026-10-08 06:11:00');
INSERT INTO public.stock_movements VALUES (348, 5, 7, 1, 'sale', -1, 148, 'Sale INV-20261008-0004', 'sale', 181, 2, '2026-10-08 06:11:00');
INSERT INTO public.stock_movements VALUES (349, 2, 3, 1, 'sale', -3, 348, 'Sale INV-20261008-0005', 'sale', 182, 2, '2026-10-08 06:55:00');
INSERT INTO public.stock_movements VALUES (350, 1, 1, 1, 'sale', -7, 753, 'Sale INV-20261008-0006', 'sale', 183, 2, '2026-10-08 09:11:00');
INSERT INTO public.stock_movements VALUES (351, 12, 14, 1, 'sale', -1, 177, 'Sale INV-20261008-0007', 'sale', 184, 2, '2026-10-08 11:23:00');
INSERT INTO public.stock_movements VALUES (352, 10, 12, 1, 'sale', -2, 173, 'Sale INV-20261008-0008', 'sale', 185, 2, '2026-10-08 13:45:00');
INSERT INTO public.stock_movements VALUES (353, 17, 19, 1, 'sale', -1, 119, 'Sale INV-20261008-0009', 'sale', 186, 2, '2026-10-08 13:48:00');
INSERT INTO public.stock_movements VALUES (354, 15, 17, 1, 'sale', -1, 72, 'Sale INV-20261008-0009', 'sale', 186, 2, '2026-10-08 13:48:00');
INSERT INTO public.stock_movements VALUES (355, 7, 9, 1, 'sale', -2, 218, 'Sale INV-20261008-0009', 'sale', 186, 2, '2026-10-08 13:48:00');
INSERT INTO public.stock_movements VALUES (356, 3, 4, 1, 'sale', -2, 119, 'Sale INV-20261008-0010', 'sale', 187, 2, '2026-10-08 14:29:00');
INSERT INTO public.stock_movements VALUES (357, 16, 18, 1, 'sale', -1, 50, 'Sale INV-20261008-0010', 'sale', 187, 2, '2026-10-08 14:29:00');
INSERT INTO public.stock_movements VALUES (358, 14, 16, 1, 'sale', -1, 144, 'Sale INV-20261008-0011', 'sale', 188, 2, '2026-10-08 14:57:00');
INSERT INTO public.stock_movements VALUES (359, 11, 13, 1, 'sale', -3, 382, 'Sale INV-20261009-0001', 'sale', 189, 2, '2026-10-09 04:46:00');
INSERT INTO public.stock_movements VALUES (360, 7, 9, 1, 'sale', -2, 216, 'Sale INV-20261009-0001', 'sale', 189, 2, '2026-10-09 04:46:00');
INSERT INTO public.stock_movements VALUES (361, 5, 7, 1, 'sale', -1, 147, 'Sale INV-20261009-0002', 'sale', 190, 2, '2026-10-09 05:15:00');
INSERT INTO public.stock_movements VALUES (362, 1, 1, 1, 'sale', -7, 746, 'Sale INV-20261009-0002', 'sale', 190, 2, '2026-10-09 05:15:00');
INSERT INTO public.stock_movements VALUES (363, 19, 22, 1, 'sale', -1, 56, 'Sale INV-20261009-0003', 'sale', 191, 2, '2026-10-09 05:50:00');
INSERT INTO public.stock_movements VALUES (364, 2, 3, 1, 'sale', -3, 345, 'Sale INV-20261009-0004', 'sale', 192, 2, '2026-10-09 06:11:00');
INSERT INTO public.stock_movements VALUES (365, 18, 21, 1, 'sale', -1, 68, 'Sale INV-20261009-0005', 'sale', 193, 2, '2026-10-09 06:20:00');
INSERT INTO public.stock_movements VALUES (366, 3, 4, 1, 'sale', -1, 118, 'Sale INV-20261009-0006', 'sale', 194, 1, '2026-10-09 06:27:00');
INSERT INTO public.stock_movements VALUES (367, 4, 5, 1, 'sale', -2, 153, 'Sale INV-20261009-0006', 'sale', 194, 1, '2026-10-09 06:27:00');
INSERT INTO public.stock_movements VALUES (368, 10, 12, 1, 'sale', -2, 171, 'Sale INV-20261009-0007', 'sale', 195, 2, '2026-10-09 08:48:00');
INSERT INTO public.stock_movements VALUES (369, 12, 14, 1, 'sale', -1, 176, 'Sale INV-20261009-0008', 'sale', 196, 2, '2026-10-09 12:37:00');
INSERT INTO public.stock_movements VALUES (370, 17, 19, 1, 'sale', -1, 118, 'Sale INV-20261009-0008', 'sale', 196, 2, '2026-10-09 12:37:00');
INSERT INTO public.stock_movements VALUES (371, 15, 17, 1, 'sale', -1, 71, 'Sale INV-20261009-0008', 'sale', 196, 2, '2026-10-09 12:37:00');
INSERT INTO public.stock_movements VALUES (372, 6, 8, 1, 'sale', -1, 128, 'Sale INV-20261009-0009', 'sale', 197, 1, '2026-10-09 12:47:00');
INSERT INTO public.stock_movements VALUES (373, 9, 11, 1, 'sale', -4, 457, 'Sale INV-20261009-0009', 'sale', 197, 1, '2026-10-09 12:47:00');
INSERT INTO public.stock_movements VALUES (374, 14, 16, 1, 'sale', -1, 143, 'Sale INV-20261009-0009', 'sale', 197, 1, '2026-10-09 12:47:00');
INSERT INTO public.stock_movements VALUES (375, 11, 13, 1, 'sale', -2, 380, 'Sale INV-20261010-0001', 'sale', 198, 2, '2026-10-10 05:03:00');
INSERT INTO public.stock_movements VALUES (376, 7, 9, 1, 'sale', -1, 215, 'Sale INV-20261010-0001', 'sale', 198, 2, '2026-10-10 05:03:00');
INSERT INTO public.stock_movements VALUES (377, 5, 7, 1, 'sale', -1, 146, 'Sale INV-20261010-0001', 'sale', 198, 2, '2026-10-10 05:03:00');
INSERT INTO public.stock_movements VALUES (378, 4, 5, 1, 'sale', -1, 152, 'Sale INV-20261010-0002', 'sale', 199, 2, '2026-10-10 06:54:00');
INSERT INTO public.stock_movements VALUES (379, 12, 14, 1, 'sale', -1, 175, 'Sale INV-20261010-0002', 'sale', 199, 2, '2026-10-10 06:54:00');
INSERT INTO public.stock_movements VALUES (380, 3, 4, 1, 'sale', -1, 117, 'Sale INV-20261010-0002', 'sale', 199, 2, '2026-10-10 06:54:00');
INSERT INTO public.stock_movements VALUES (381, 9, 11, 1, 'sale', -3, 454, 'Sale INV-20261010-0003', 'sale', 200, 2, '2026-10-10 11:31:00');
INSERT INTO public.stock_movements VALUES (382, 10, 12, 1, 'sale', -2, 169, 'Sale INV-20261010-0004', 'sale', 201, 2, '2026-10-10 12:58:00');
INSERT INTO public.stock_movements VALUES (383, 1, 1, 1, 'sale', -5, 741, 'Sale INV-20261010-0004', 'sale', 201, 2, '2026-10-10 12:58:00');
INSERT INTO public.stock_movements VALUES (384, 14, 16, 1, 'sale', -1, 142, 'Sale INV-20261010-0004', 'sale', 201, 2, '2026-10-10 12:58:00');
INSERT INTO public.stock_movements VALUES (385, 16, 18, 1, 'sale', -1, 49, 'Sale INV-20261010-0005', 'sale', 202, 2, '2026-10-10 15:32:00');
INSERT INTO public.stock_movements VALUES (386, 17, 19, 1, 'sale', -1, 117, 'Sale INV-20261010-0005', 'sale', 202, 2, '2026-10-10 15:32:00');
INSERT INTO public.stock_movements VALUES (387, 2, 3, 1, 'sale', -2, 343, 'Sale INV-20261010-0006', 'sale', 203, 2, '2026-10-10 15:37:00');
INSERT INTO public.stock_movements VALUES (388, 17, 19, 1, 'sale', -1, 116, 'Sale INV-20261011-0001', 'sale', 204, 2, '2026-10-11 06:20:00');
INSERT INTO public.stock_movements VALUES (389, 10, 12, 1, 'sale', -1, 168, 'Sale INV-20261011-0001', 'sale', 204, 2, '2026-10-11 06:20:00');
INSERT INTO public.stock_movements VALUES (390, 11, 13, 1, 'sale', -2, 378, 'Sale INV-20261011-0002', 'sale', 205, 2, '2026-10-11 07:39:00');
INSERT INTO public.stock_movements VALUES (391, 4, 5, 1, 'sale', -1, 151, 'Sale INV-20261011-0002', 'sale', 205, 2, '2026-10-11 07:39:00');
INSERT INTO public.stock_movements VALUES (392, 2, 3, 1, 'sale', -2, 341, 'Sale INV-20261011-0002', 'sale', 205, 2, '2026-10-11 07:39:00');
INSERT INTO public.stock_movements VALUES (393, 5, 7, 1, 'sale', -1, 145, 'Sale INV-20261011-0003', 'sale', 206, 1, '2026-10-11 09:28:00');
INSERT INTO public.stock_movements VALUES (394, 3, 4, 1, 'sale', -1, 116, 'Sale INV-20261011-0003', 'sale', 206, 1, '2026-10-11 09:28:00');
INSERT INTO public.stock_movements VALUES (395, 1, 1, 1, 'sale', -6, 735, 'Sale INV-20261011-0004', 'sale', 207, 2, '2026-10-11 10:56:00');
INSERT INTO public.stock_movements VALUES (396, 9, 11, 1, 'sale', -3, 451, 'Sale INV-20261011-0005', 'sale', 208, 1, '2026-10-11 11:07:00');
INSERT INTO public.stock_movements VALUES (397, 7, 9, 1, 'sale', -1, 214, 'Sale INV-20261011-0006', 'sale', 209, 2, '2026-10-11 13:07:00');
INSERT INTO public.stock_movements VALUES (398, 14, 16, 1, 'sale', -1, 141, 'Sale INV-20261011-0007', 'sale', 210, 2, '2026-10-11 14:53:00');
INSERT INTO public.stock_movements VALUES (399, 12, 14, 1, 'sale', -1, 174, 'Sale INV-20261011-0008', 'sale', 211, 2, '2026-10-11 15:37:00');
INSERT INTO public.stock_movements VALUES (400, 5, 7, 1, 'sale', -1, 144, 'Sale INV-20261012-0001', 'sale', 212, 2, '2026-10-12 06:43:00');
INSERT INTO public.stock_movements VALUES (401, 12, 14, 1, 'sale', -2, 172, 'Sale INV-20261012-0001', 'sale', 212, 2, '2026-10-12 06:43:00');
INSERT INTO public.stock_movements VALUES (402, 7, 9, 1, 'sale', -2, 212, 'Sale INV-20261012-0002', 'sale', 213, 2, '2026-10-12 08:33:00');
INSERT INTO public.stock_movements VALUES (403, 10, 12, 1, 'sale', -2, 166, 'Sale INV-20261012-0002', 'sale', 213, 2, '2026-10-12 08:33:00');
INSERT INTO public.stock_movements VALUES (404, 18, 21, 1, 'sale', -1, 67, 'Sale INV-20261012-0002', 'sale', 213, 2, '2026-10-12 08:33:00');
INSERT INTO public.stock_movements VALUES (405, 2, 3, 1, 'sale', -3, 338, 'Sale INV-20261012-0003', 'sale', 214, 2, '2026-10-12 12:08:00');
INSERT INTO public.stock_movements VALUES (406, 3, 4, 1, 'sale', -2, 114, 'Sale INV-20261012-0004', 'sale', 215, 2, '2026-10-12 12:09:00');
INSERT INTO public.stock_movements VALUES (407, 11, 13, 1, 'sale', -3, 375, 'Sale INV-20261012-0005', 'sale', 216, 2, '2026-10-12 12:47:00');
INSERT INTO public.stock_movements VALUES (408, 19, 22, 1, 'sale', -1, 55, 'Sale INV-20261012-0005', 'sale', 216, 2, '2026-10-12 12:47:00');
INSERT INTO public.stock_movements VALUES (409, 15, 17, 1, 'sale', -1, 70, 'Sale INV-20261012-0005', 'sale', 216, 2, '2026-10-12 12:47:00');
INSERT INTO public.stock_movements VALUES (410, 6, 8, 1, 'sale', -1, 127, 'Sale INV-20261012-0006', 'sale', 217, 2, '2026-10-12 13:10:00');
INSERT INTO public.stock_movements VALUES (411, 4, 5, 1, 'sale', -1, 150, 'Sale INV-20261012-0006', 'sale', 217, 2, '2026-10-12 13:10:00');
INSERT INTO public.stock_movements VALUES (412, 1, 1, 1, 'sale', -7, 728, 'Sale INV-20261012-0007', 'sale', 218, 2, '2026-10-12 15:09:00');
INSERT INTO public.stock_movements VALUES (413, 17, 19, 1, 'sale', -1, 115, 'Sale INV-20261012-0007', 'sale', 218, 2, '2026-10-12 15:09:00');
INSERT INTO public.stock_movements VALUES (414, 9, 11, 1, 'sale', -4, 447, 'Sale INV-20261012-0008', 'sale', 219, 2, '2026-10-12 15:46:00');
INSERT INTO public.stock_movements VALUES (415, 14, 16, 1, 'sale', -1, 140, 'Sale INV-20261012-0008', 'sale', 219, 2, '2026-10-12 15:46:00');
INSERT INTO public.stock_movements VALUES (416, 5, 7, 1, 'sale', -1, 143, 'Sale INV-20261013-0001', 'sale', 220, 2, '2026-10-13 05:10:00');
INSERT INTO public.stock_movements VALUES (417, 7, 9, 1, 'sale', -2, 210, 'Sale INV-20261013-0002', 'sale', 221, 1, '2026-10-13 07:13:00');
INSERT INTO public.stock_movements VALUES (418, 10, 12, 1, 'sale', -2, 164, 'Sale INV-20261013-0002', 'sale', 221, 1, '2026-10-13 07:13:00');
INSERT INTO public.stock_movements VALUES (419, 12, 14, 1, 'sale', -1, 171, 'Sale INV-20261013-0003', 'sale', 222, 2, '2026-10-13 07:48:00');
INSERT INTO public.stock_movements VALUES (420, 18, 21, 1, 'sale', -1, 66, 'Sale INV-20261013-0004', 'sale', 223, 2, '2026-10-13 10:51:00');
INSERT INTO public.stock_movements VALUES (421, 16, 18, 1, 'sale', -1, 48, 'Sale INV-20261013-0005', 'sale', 224, 2, '2026-10-13 11:37:00');
INSERT INTO public.stock_movements VALUES (422, 4, 5, 1, 'sale', -2, 148, 'Sale INV-20261013-0006', 'sale', 225, 2, '2026-10-13 11:39:00');
INSERT INTO public.stock_movements VALUES (423, 14, 16, 1, 'sale', -1, 139, 'Sale INV-20261013-0006', 'sale', 225, 2, '2026-10-13 11:39:00');
INSERT INTO public.stock_movements VALUES (424, 15, 17, 1, 'sale', -1, 69, 'Sale INV-20261013-0006', 'sale', 225, 2, '2026-10-13 11:39:00');
INSERT INTO public.stock_movements VALUES (425, 1, 1, 1, 'sale', -7, 721, 'Sale INV-20261013-0007', 'sale', 226, 2, '2026-10-13 13:04:00');
INSERT INTO public.stock_movements VALUES (426, 11, 13, 1, 'sale', -3, 372, 'Sale INV-20261013-0007', 'sale', 226, 2, '2026-10-13 13:04:00');
INSERT INTO public.stock_movements VALUES (427, 19, 22, 1, 'sale', -1, 54, 'Sale INV-20261013-0007', 'sale', 226, 2, '2026-10-13 13:04:00');
INSERT INTO public.stock_movements VALUES (428, 13, 15, 1, 'sale', -1, 17, 'Sale INV-20261013-0008', 'sale', 227, 1, '2026-10-13 13:52:00');
INSERT INTO public.stock_movements VALUES (429, 3, 4, 1, 'sale', -2, 112, 'Sale INV-20261013-0009', 'sale', 228, 1, '2026-10-13 14:29:00');
INSERT INTO public.stock_movements VALUES (430, 9, 11, 1, 'sale', -4, 443, 'Sale INV-20261013-0009', 'sale', 228, 1, '2026-10-13 14:29:00');
INSERT INTO public.stock_movements VALUES (431, 2, 3, 1, 'sale', -3, 335, 'Sale INV-20261013-0009', 'sale', 228, 1, '2026-10-13 14:29:00');
INSERT INTO public.stock_movements VALUES (432, 17, 19, 1, 'sale', -1, 114, 'Sale INV-20261013-0010', 'sale', 229, 2, '2026-10-13 14:56:00');
INSERT INTO public.stock_movements VALUES (433, 6, 8, 1, 'sale', -1, 126, 'Sale INV-20261013-0011', 'sale', 230, 2, '2026-10-13 15:09:00');
INSERT INTO public.stock_movements VALUES (434, 2, 3, 1, 'sale', -3, 332, 'Sale INV-20261014-0001', 'sale', 231, 2, '2026-10-14 06:27:00');
INSERT INTO public.stock_movements VALUES (435, 4, 5, 1, 'sale', -1, 147, 'Sale INV-20261014-0001', 'sale', 231, 2, '2026-10-14 06:27:00');
INSERT INTO public.stock_movements VALUES (436, 7, 9, 1, 'sale', -2, 208, 'Sale INV-20261014-0002', 'sale', 232, 2, '2026-10-14 07:14:00');
INSERT INTO public.stock_movements VALUES (437, 12, 14, 1, 'sale', -2, 169, 'Sale INV-20261014-0003', 'sale', 233, 2, '2026-10-14 08:49:00');
INSERT INTO public.stock_movements VALUES (438, 5, 7, 1, 'sale', -1, 142, 'Sale INV-20261014-0004', 'sale', 234, 1, '2026-10-14 10:19:00');
INSERT INTO public.stock_movements VALUES (439, 16, 18, 1, 'sale', -1, 47, 'Sale INV-20261014-0004', 'sale', 234, 1, '2026-10-14 10:19:00');
INSERT INTO public.stock_movements VALUES (440, 15, 17, 1, 'sale', -1, 68, 'Sale INV-20261014-0004', 'sale', 234, 1, '2026-10-14 10:19:00');
INSERT INTO public.stock_movements VALUES (441, 14, 16, 1, 'sale', -1, 138, 'Sale INV-20261014-0005', 'sale', 235, 2, '2026-10-14 10:25:00');
INSERT INTO public.stock_movements VALUES (442, 11, 13, 1, 'sale', -3, 369, 'Sale INV-20261014-0005', 'sale', 235, 2, '2026-10-14 10:25:00');
INSERT INTO public.stock_movements VALUES (443, 3, 4, 1, 'sale', -1, 111, 'Sale INV-20261014-0006', 'sale', 236, 1, '2026-10-14 10:37:00');
INSERT INTO public.stock_movements VALUES (444, 10, 12, 1, 'sale', -2, 162, 'Sale INV-20261014-0007', 'sale', 237, 2, '2026-10-14 12:10:00');
INSERT INTO public.stock_movements VALUES (445, 6, 8, 1, 'sale', -1, 125, 'Sale INV-20261014-0008', 'sale', 238, 2, '2026-10-14 15:29:00');
INSERT INTO public.stock_movements VALUES (446, 1, 1, 1, 'sale', -7, 714, 'Sale INV-20261014-0008', 'sale', 238, 2, '2026-10-14 15:29:00');
INSERT INTO public.stock_movements VALUES (447, 9, 11, 1, 'sale', -4, 439, 'Sale INV-20261014-0008', 'sale', 238, 2, '2026-10-14 15:29:00');
INSERT INTO public.stock_movements VALUES (448, 17, 19, 1, 'sale', -1, 113, 'Sale INV-20261014-0009', 'sale', 239, 2, '2026-10-14 15:52:00');
INSERT INTO public.stock_movements VALUES (449, 1, 1, 1, 'sale', -7, 707, 'Sale INV-20261015-0001', 'sale', 240, 1, '2026-10-15 04:06:00');
INSERT INTO public.stock_movements VALUES (450, 12, 14, 1, 'sale', -1, 168, 'Sale INV-20261015-0002', 'sale', 241, 2, '2026-10-15 04:09:00');
INSERT INTO public.stock_movements VALUES (451, 3, 4, 1, 'sale', -1, 110, 'Sale INV-20261015-0003', 'sale', 242, 2, '2026-10-15 06:23:00');
INSERT INTO public.stock_movements VALUES (452, 5, 7, 1, 'sale', -1, 141, 'Sale INV-20261015-0004', 'sale', 243, 2, '2026-10-15 07:03:00');
INSERT INTO public.stock_movements VALUES (453, 6, 8, 1, 'sale', -1, 124, 'Sale INV-20261015-0004', 'sale', 243, 2, '2026-10-15 07:03:00');
INSERT INTO public.stock_movements VALUES (454, 10, 12, 1, 'sale', -2, 160, 'Sale INV-20261015-0004', 'sale', 243, 2, '2026-10-15 07:03:00');
INSERT INTO public.stock_movements VALUES (455, 19, 22, 1, 'sale', -1, 53, 'Sale INV-20261015-0005', 'sale', 244, 2, '2026-10-15 10:02:00');
INSERT INTO public.stock_movements VALUES (456, 4, 5, 1, 'sale', -1, 146, 'Sale INV-20261015-0005', 'sale', 244, 2, '2026-10-15 10:02:00');
INSERT INTO public.stock_movements VALUES (457, 2, 3, 1, 'sale', -3, 329, 'Sale INV-20261015-0006', 'sale', 245, 2, '2026-10-15 12:56:00');
INSERT INTO public.stock_movements VALUES (458, 14, 16, 1, 'sale', -2, 136, 'Sale INV-20261015-0007', 'sale', 246, 1, '2026-10-15 13:02:00');
INSERT INTO public.stock_movements VALUES (459, 11, 13, 1, 'sale', -3, 366, 'Sale INV-20261015-0008', 'sale', 247, 2, '2026-10-15 13:38:00');
INSERT INTO public.stock_movements VALUES (460, 7, 9, 1, 'sale', -2, 206, 'Sale INV-20261015-0008', 'sale', 247, 2, '2026-10-15 13:38:00');
INSERT INTO public.stock_movements VALUES (461, 9, 11, 1, 'sale', -4, 435, 'Sale INV-20261015-0008', 'sale', 247, 2, '2026-10-15 13:38:00');
INSERT INTO public.stock_movements VALUES (462, 15, 17, 1, 'sale', -1, 67, 'Sale INV-20261015-0009', 'sale', 248, 2, '2026-10-15 15:15:00');
INSERT INTO public.stock_movements VALUES (463, 18, 21, 1, 'sale', -1, 65, 'Sale INV-20261015-0009', 'sale', 248, 2, '2026-10-15 15:15:00');
INSERT INTO public.stock_movements VALUES (464, 17, 19, 1, 'sale', -1, 112, 'Sale INV-20261015-0009', 'sale', 248, 2, '2026-10-15 15:15:00');
INSERT INTO public.stock_movements VALUES (465, 6, 8, 1, 'sale', -1, 123, 'Sale INV-20261016-0001', 'sale', 249, 2, '2026-10-16 04:30:00');
INSERT INTO public.stock_movements VALUES (466, 2, 3, 1, 'sale', -3, 326, 'Sale INV-20261016-0001', 'sale', 249, 2, '2026-10-16 04:30:00');
INSERT INTO public.stock_movements VALUES (467, 9, 11, 1, 'sale', -4, 431, 'Sale INV-20261016-0002', 'sale', 250, 2, '2026-10-16 05:27:00');
INSERT INTO public.stock_movements VALUES (468, 11, 13, 1, 'sale', -3, 363, 'Sale INV-20261016-0002', 'sale', 250, 2, '2026-10-16 05:27:00');
INSERT INTO public.stock_movements VALUES (469, 14, 16, 1, 'sale', -1, 135, 'Sale INV-20261016-0002', 'sale', 250, 2, '2026-10-16 05:27:00');
INSERT INTO public.stock_movements VALUES (470, 19, 22, 1, 'sale', -1, 52, 'Sale INV-20261016-0003', 'sale', 251, 2, '2026-10-16 07:32:00');
INSERT INTO public.stock_movements VALUES (471, 17, 19, 1, 'sale', -1, 111, 'Sale INV-20261016-0004', 'sale', 252, 2, '2026-10-16 08:34:00');
INSERT INTO public.stock_movements VALUES (472, 12, 14, 1, 'sale', -2, 166, 'Sale INV-20261016-0005', 'sale', 253, 2, '2026-10-16 09:06:00');
INSERT INTO public.stock_movements VALUES (473, 18, 21, 1, 'sale', -1, 64, 'Sale INV-20261016-0006', 'sale', 254, 2, '2026-10-16 09:24:00');
INSERT INTO public.stock_movements VALUES (474, 7, 9, 1, 'sale', -2, 204, 'Sale INV-20261016-0006', 'sale', 254, 2, '2026-10-16 09:24:00');
INSERT INTO public.stock_movements VALUES (475, 3, 4, 1, 'sale', -1, 109, 'Sale INV-20261016-0007', 'sale', 255, 2, '2026-10-16 09:48:00');
INSERT INTO public.stock_movements VALUES (476, 4, 5, 1, 'sale', -1, 145, 'Sale INV-20261016-0008', 'sale', 256, 2, '2026-10-16 10:33:00');
INSERT INTO public.stock_movements VALUES (477, 10, 12, 1, 'sale', -2, 158, 'Sale INV-20261016-0008', 'sale', 256, 2, '2026-10-16 10:33:00');
INSERT INTO public.stock_movements VALUES (478, 15, 17, 1, 'sale', -1, 66, 'Sale INV-20261016-0009', 'sale', 257, 2, '2026-10-16 12:32:00');
INSERT INTO public.stock_movements VALUES (479, 1, 1, 1, 'sale', -7, 700, 'Sale INV-20261016-0010', 'sale', 258, 2, '2026-10-16 13:26:00');
INSERT INTO public.stock_movements VALUES (480, 5, 7, 1, 'sale', -2, 139, 'Sale INV-20261016-0010', 'sale', 258, 2, '2026-10-16 13:26:00');
INSERT INTO public.stock_movements VALUES (481, 17, 19, 1, 'sale', -1, 110, 'Sale INV-20261017-0001', 'sale', 259, 2, '2026-10-17 06:18:00');
INSERT INTO public.stock_movements VALUES (482, 10, 12, 1, 'sale', -2, 156, 'Sale INV-20261017-0002', 'sale', 260, 1, '2026-10-17 07:34:00');
INSERT INTO public.stock_movements VALUES (483, 11, 13, 1, 'sale', -3, 360, 'Sale INV-20261017-0002', 'sale', 260, 1, '2026-10-17 07:34:00');
INSERT INTO public.stock_movements VALUES (484, 4, 5, 1, 'sale', -2, 143, 'Sale INV-20261017-0002', 'sale', 260, 1, '2026-10-17 07:34:00');
INSERT INTO public.stock_movements VALUES (485, 5, 7, 1, 'sale', -1, 138, 'Sale INV-20261017-0003', 'sale', 261, 2, '2026-10-17 08:12:00');
INSERT INTO public.stock_movements VALUES (486, 1, 1, 1, 'sale', -6, 694, 'Sale INV-20261017-0003', 'sale', 261, 2, '2026-10-17 08:12:00');
INSERT INTO public.stock_movements VALUES (487, 9, 11, 1, 'sale', -4, 427, 'Sale INV-20261017-0004', 'sale', 262, 2, '2026-10-17 09:07:00');
INSERT INTO public.stock_movements VALUES (488, 15, 17, 1, 'sale', -1, 65, 'Sale INV-20261017-0005', 'sale', 263, 2, '2026-10-17 09:26:00');
INSERT INTO public.stock_movements VALUES (489, 14, 16, 1, 'sale', -1, 134, 'Sale INV-20261017-0005', 'sale', 263, 2, '2026-10-17 09:26:00');
INSERT INTO public.stock_movements VALUES (490, 7, 9, 1, 'sale', -2, 202, 'Sale INV-20261017-0005', 'sale', 263, 2, '2026-10-17 09:26:00');
INSERT INTO public.stock_movements VALUES (491, 12, 14, 1, 'sale', -1, 165, 'Sale INV-20261017-0006', 'sale', 264, 2, '2026-10-17 09:33:00');
INSERT INTO public.stock_movements VALUES (492, 2, 3, 1, 'sale', -3, 323, 'Sale INV-20261017-0007', 'sale', 265, 1, '2026-10-17 11:25:00');
INSERT INTO public.stock_movements VALUES (493, 6, 8, 1, 'sale', -1, 122, 'Sale INV-20261017-0008', 'sale', 266, 2, '2026-10-17 11:30:00');
INSERT INTO public.stock_movements VALUES (494, 16, 18, 1, 'sale', -1, 46, 'Sale INV-20261017-0008', 'sale', 266, 2, '2026-10-17 11:30:00');
INSERT INTO public.stock_movements VALUES (495, 3, 4, 1, 'sale', -1, 108, 'Sale INV-20261017-0009', 'sale', 267, 2, '2026-10-17 14:06:00');
INSERT INTO public.stock_movements VALUES (496, 12, 14, 1, 'sale', -1, 164, 'Sale INV-20261018-0001', 'sale', 268, 2, '2026-10-18 05:58:00');
INSERT INTO public.stock_movements VALUES (497, 2, 3, 1, 'sale', -2, 321, 'Sale INV-20261018-0002', 'sale', 269, 2, '2026-10-18 07:31:00');
INSERT INTO public.stock_movements VALUES (498, 11, 13, 1, 'sale', -2, 358, 'Sale INV-20261018-0002', 'sale', 269, 2, '2026-10-18 07:31:00');
INSERT INTO public.stock_movements VALUES (499, 10, 12, 1, 'sale', -2, 154, 'Sale INV-20261018-0002', 'sale', 269, 2, '2026-10-18 07:31:00');
INSERT INTO public.stock_movements VALUES (500, 17, 19, 1, 'sale', -1, 109, 'Sale INV-20261018-0003', 'sale', 270, 2, '2026-10-18 09:26:00');
INSERT INTO public.stock_movements VALUES (501, 14, 16, 1, 'sale', -1, 133, 'Sale INV-20261018-0003', 'sale', 270, 2, '2026-10-18 09:26:00');
INSERT INTO public.stock_movements VALUES (502, 9, 11, 1, 'sale', -3, 424, 'Sale INV-20261018-0004', 'sale', 271, 1, '2026-10-18 09:39:00');
INSERT INTO public.stock_movements VALUES (503, 1, 1, 1, 'sale', -5, 689, 'Sale INV-20261018-0004', 'sale', 271, 1, '2026-10-18 09:39:00');
INSERT INTO public.stock_movements VALUES (504, 5, 7, 1, 'sale', -1, 137, 'Sale INV-20261018-0004', 'sale', 271, 1, '2026-10-18 09:39:00');
INSERT INTO public.stock_movements VALUES (505, 4, 5, 1, 'sale', -2, 141, 'Sale INV-20261018-0005', 'sale', 272, 2, '2026-10-18 09:53:00');
INSERT INTO public.stock_movements VALUES (506, 3, 4, 1, 'sale', -1, 107, 'Sale INV-20261018-0006', 'sale', 273, 2, '2026-10-18 10:23:00');
INSERT INTO public.stock_movements VALUES (507, 7, 9, 1, 'sale', -2, 200, 'Sale INV-20261018-0006', 'sale', 273, 2, '2026-10-18 10:23:00');
INSERT INTO public.stock_movements VALUES (508, 6, 8, 1, 'sale', -1, 121, 'Sale INV-20261018-0006', 'sale', 273, 2, '2026-10-18 10:23:00');
INSERT INTO public.stock_movements VALUES (509, 18, 21, 1, 'sale', -1, 63, 'Sale INV-20261018-0007', 'sale', 274, 2, '2026-10-18 12:42:00');
INSERT INTO public.stock_movements VALUES (510, 12, 14, 1, 'sale', -2, 162, 'Sale INV-20261019-0001', 'sale', 275, 2, '2026-10-19 05:56:00');
INSERT INTO public.stock_movements VALUES (511, 19, 22, 1, 'sale', -1, 51, 'Sale INV-20261019-0001', 'sale', 275, 2, '2026-10-19 05:56:00');
INSERT INTO public.stock_movements VALUES (512, 6, 8, 1, 'sale', -1, 120, 'Sale INV-20261019-0001', 'sale', 275, 2, '2026-10-19 05:56:00');
INSERT INTO public.stock_movements VALUES (513, 4, 5, 1, 'sale', -2, 139, 'Sale INV-20261019-0002', 'sale', 276, 2, '2026-10-19 11:13:00');
INSERT INTO public.stock_movements VALUES (514, 14, 16, 1, 'sale', -2, 131, 'Sale INV-20261019-0002', 'sale', 276, 2, '2026-10-19 11:13:00');
INSERT INTO public.stock_movements VALUES (515, 1, 1, 1, 'sale', -7, 682, 'Sale INV-20261019-0002', 'sale', 276, 2, '2026-10-19 11:13:00');
INSERT INTO public.stock_movements VALUES (516, 7, 9, 1, 'sale', -2, 198, 'Sale INV-20261019-0003', 'sale', 277, 2, '2026-10-19 13:28:00');
INSERT INTO public.stock_movements VALUES (517, 3, 4, 1, 'sale', -1, 106, 'Sale INV-20261019-0004', 'sale', 278, 2, '2026-10-19 14:11:00');
INSERT INTO public.stock_movements VALUES (518, 9, 11, 1, 'sale', -4, 420, 'Sale INV-20261019-0004', 'sale', 278, 2, '2026-10-19 14:11:00');
INSERT INTO public.stock_movements VALUES (519, 11, 13, 1, 'sale', -3, 355, 'Sale INV-20261019-0005', 'sale', 279, 2, '2026-10-19 14:32:00');
INSERT INTO public.stock_movements VALUES (520, 17, 19, 1, 'sale', -1, 108, 'Sale INV-20261019-0005', 'sale', 279, 2, '2026-10-19 14:32:00');
INSERT INTO public.stock_movements VALUES (521, 10, 12, 1, 'sale', -2, 152, 'Sale INV-20261019-0005', 'sale', 279, 2, '2026-10-19 14:32:00');
INSERT INTO public.stock_movements VALUES (522, 16, 18, 1, 'sale', -1, 45, 'Sale INV-20261019-0006', 'sale', 280, 2, '2026-10-19 14:34:00');
INSERT INTO public.stock_movements VALUES (523, 2, 3, 1, 'sale', -3, 318, 'Sale INV-20261019-0007', 'sale', 281, 2, '2026-10-19 15:28:00');
INSERT INTO public.stock_movements VALUES (524, 5, 7, 1, 'sale', -1, 136, 'Sale INV-20261019-0008', 'sale', 282, 2, '2026-10-19 15:50:00');
INSERT INTO public.stock_movements VALUES (525, 15, 17, 1, 'sale', -1, 64, 'Sale INV-20261019-0008', 'sale', 282, 2, '2026-10-19 15:50:00');
INSERT INTO public.stock_movements VALUES (526, 4, 5, 1, 'sale', -1, 138, 'Sale INV-20261020-0001', 'sale', 283, 2, '2026-10-20 05:00:00');
INSERT INTO public.stock_movements VALUES (527, 6, 8, 1, 'sale', -1, 119, 'Sale INV-20261020-0002', 'sale', 284, 1, '2026-10-20 06:18:00');
INSERT INTO public.stock_movements VALUES (528, 15, 17, 1, 'sale', -1, 63, 'Sale INV-20261020-0003', 'sale', 285, 2, '2026-10-20 08:13:00');
INSERT INTO public.stock_movements VALUES (529, 11, 13, 1, 'sale', -3, 352, 'Sale INV-20261020-0003', 'sale', 285, 2, '2026-10-20 08:13:00');
INSERT INTO public.stock_movements VALUES (530, 3, 4, 1, 'sale', -1, 105, 'Sale INV-20261020-0004', 'sale', 286, 2, '2026-10-20 09:04:00');
INSERT INTO public.stock_movements VALUES (531, 10, 12, 1, 'sale', -2, 150, 'Sale INV-20261020-0005', 'sale', 287, 2, '2026-10-20 10:52:00');
INSERT INTO public.stock_movements VALUES (532, 9, 11, 1, 'sale', -4, 416, 'Sale INV-20261020-0006', 'sale', 288, 2, '2026-10-20 11:29:00');
INSERT INTO public.stock_movements VALUES (533, 18, 21, 1, 'sale', -1, 62, 'Sale INV-20261020-0007', 'sale', 289, 2, '2026-10-20 12:19:00');
INSERT INTO public.stock_movements VALUES (534, 7, 9, 1, 'sale', -2, 196, 'Sale INV-20261020-0008', 'sale', 290, 2, '2026-10-20 14:24:00');
INSERT INTO public.stock_movements VALUES (535, 12, 14, 1, 'sale', -1, 161, 'Sale INV-20261020-0008', 'sale', 290, 2, '2026-10-20 14:24:00');
INSERT INTO public.stock_movements VALUES (536, 2, 3, 1, 'sale', -3, 315, 'Sale INV-20261020-0009', 'sale', 291, 2, '2026-10-20 14:42:00');
INSERT INTO public.stock_movements VALUES (537, 17, 19, 1, 'sale', -1, 107, 'Sale INV-20261020-0009', 'sale', 291, 2, '2026-10-20 14:42:00');
INSERT INTO public.stock_movements VALUES (538, 16, 18, 1, 'sale', -1, 44, 'Sale INV-20261020-0010', 'sale', 292, 2, '2026-10-20 15:11:00');
INSERT INTO public.stock_movements VALUES (539, 5, 7, 1, 'sale', -1, 135, 'Sale INV-20261020-0010', 'sale', 292, 2, '2026-10-20 15:11:00');
INSERT INTO public.stock_movements VALUES (540, 1, 1, 1, 'sale', -7, 675, 'Sale INV-20261020-0011', 'sale', 293, 2, '2026-10-20 16:00:00');
INSERT INTO public.stock_movements VALUES (541, 14, 16, 1, 'sale', -2, 129, 'Sale INV-20261020-0011', 'sale', 293, 2, '2026-10-20 16:00:00');
INSERT INTO public.stock_movements VALUES (542, 4, 5, 1, 'sale', -1, 137, 'Sale INV-20261021-0001', 'sale', 294, 2, '2026-10-21 04:09:00');
INSERT INTO public.stock_movements VALUES (543, 3, 4, 1, 'sale', -1, 104, 'Sale INV-20261021-0001', 'sale', 294, 2, '2026-10-21 04:09:00');
INSERT INTO public.stock_movements VALUES (544, 15, 17, 1, 'sale', -1, 62, 'Sale INV-20261021-0001', 'sale', 294, 2, '2026-10-21 04:09:00');
INSERT INTO public.stock_movements VALUES (545, 2, 3, 1, 'sale', -3, 312, 'Sale INV-20261021-0002', 'sale', 295, 2, '2026-10-21 05:45:00');
INSERT INTO public.stock_movements VALUES (546, 10, 12, 1, 'sale', -2, 148, 'Sale INV-20261021-0003', 'sale', 296, 2, '2026-10-21 06:42:00');
INSERT INTO public.stock_movements VALUES (547, 14, 16, 1, 'sale', -1, 128, 'Sale INV-20261021-0003', 'sale', 296, 2, '2026-10-21 06:42:00');
INSERT INTO public.stock_movements VALUES (548, 7, 9, 1, 'sale', -2, 194, 'Sale INV-20261021-0004', 'sale', 297, 2, '2026-10-21 07:38:00');
INSERT INTO public.stock_movements VALUES (549, 5, 7, 1, 'sale', -1, 134, 'Sale INV-20261021-0005', 'sale', 298, 2, '2026-10-21 10:20:00');
INSERT INTO public.stock_movements VALUES (550, 1, 1, 1, 'sale', -7, 668, 'Sale INV-20261021-0006', 'sale', 299, 2, '2026-10-21 14:56:00');
INSERT INTO public.stock_movements VALUES (551, 17, 19, 1, 'sale', -1, 106, 'Sale INV-20261021-0007', 'sale', 300, 1, '2026-10-21 15:50:00');
INSERT INTO public.stock_movements VALUES (552, 9, 11, 1, 'sale', -4, 412, 'Sale INV-20261021-0007', 'sale', 300, 1, '2026-10-21 15:50:00');
INSERT INTO public.stock_movements VALUES (553, 12, 14, 1, 'sale', -2, 159, 'Sale INV-20261021-0007', 'sale', 300, 1, '2026-10-21 15:50:00');
INSERT INTO public.stock_movements VALUES (554, 6, 8, 1, 'sale', -1, 118, 'Sale INV-20261021-0008', 'sale', 301, 2, '2026-10-21 15:56:00');
INSERT INTO public.stock_movements VALUES (555, 11, 13, 1, 'sale', -3, 349, 'Sale INV-20261021-0008', 'sale', 301, 2, '2026-10-21 15:56:00');
INSERT INTO public.stock_movements VALUES (556, 17, 19, 1, 'sale', -1, 105, 'Sale INV-20261022-0001', 'sale', 302, 1, '2026-10-22 04:17:00');
INSERT INTO public.stock_movements VALUES (557, 1, 1, 1, 'sale', -7, 661, 'Sale INV-20261022-0002', 'sale', 303, 2, '2026-10-22 05:25:00');
INSERT INTO public.stock_movements VALUES (558, 13, 15, 1, 'sale', -1, 16, 'Sale INV-20261022-0002', 'sale', 303, 2, '2026-10-22 05:25:00');
INSERT INTO public.stock_movements VALUES (559, 9, 11, 1, 'sale', -4, 408, 'Sale INV-20261022-0003', 'sale', 304, 2, '2026-10-22 05:28:00');
INSERT INTO public.stock_movements VALUES (560, 15, 17, 1, 'sale', -1, 61, 'Sale INV-20261022-0004', 'sale', 305, 2, '2026-10-22 05:55:00');
INSERT INTO public.stock_movements VALUES (561, 2, 3, 1, 'sale', -3, 309, 'Sale INV-20261022-0004', 'sale', 305, 2, '2026-10-22 05:55:00');
INSERT INTO public.stock_movements VALUES (562, 7, 9, 1, 'sale', -2, 192, 'Sale INV-20261022-0004', 'sale', 305, 2, '2026-10-22 05:55:00');
INSERT INTO public.stock_movements VALUES (563, 11, 13, 1, 'sale', -3, 346, 'Sale INV-20261022-0005', 'sale', 306, 2, '2026-10-22 09:17:00');
INSERT INTO public.stock_movements VALUES (564, 16, 18, 1, 'sale', -1, 43, 'Sale INV-20261022-0006', 'sale', 307, 2, '2026-10-22 10:09:00');
INSERT INTO public.stock_movements VALUES (565, 3, 4, 1, 'sale', -1, 103, 'Sale INV-20261022-0007', 'sale', 308, 2, '2026-10-22 10:14:00');
INSERT INTO public.stock_movements VALUES (566, 18, 21, 1, 'sale', -1, 61, 'Sale INV-20261022-0007', 'sale', 308, 2, '2026-10-22 10:14:00');
INSERT INTO public.stock_movements VALUES (567, 6, 8, 1, 'sale', -1, 117, 'Sale INV-20261022-0007', 'sale', 308, 2, '2026-10-22 10:14:00');
INSERT INTO public.stock_movements VALUES (568, 10, 12, 1, 'sale', -2, 146, 'Sale INV-20261022-0008', 'sale', 309, 2, '2026-10-22 10:47:00');
INSERT INTO public.stock_movements VALUES (569, 14, 16, 1, 'sale', -1, 127, 'Sale INV-20261022-0009', 'sale', 310, 2, '2026-10-22 13:09:00');
INSERT INTO public.stock_movements VALUES (570, 4, 5, 1, 'sale', -2, 135, 'Sale INV-20261022-0010', 'sale', 311, 2, '2026-10-22 15:58:00');
INSERT INTO public.stock_movements VALUES (571, 5, 7, 1, 'sale', -1, 133, 'Sale INV-20261022-0010', 'sale', 311, 2, '2026-10-22 15:58:00');
INSERT INTO public.stock_movements VALUES (572, 12, 14, 1, 'sale', -2, 157, 'Sale INV-20261022-0010', 'sale', 311, 2, '2026-10-22 15:58:00');
INSERT INTO public.stock_movements VALUES (573, 4, 5, 1, 'sale', -2, 133, 'Sale INV-20261023-0001', 'sale', 312, 2, '2026-10-23 04:47:00');
INSERT INTO public.stock_movements VALUES (574, 19, 22, 1, 'sale', -1, 50, 'Sale INV-20261023-0002', 'sale', 313, 2, '2026-10-23 06:02:00');
INSERT INTO public.stock_movements VALUES (575, 9, 11, 1, 'sale', -4, 404, 'Sale INV-20261023-0002', 'sale', 313, 2, '2026-10-23 06:02:00');
INSERT INTO public.stock_movements VALUES (576, 12, 14, 1, 'sale', -1, 156, 'Sale INV-20261023-0003', 'sale', 314, 2, '2026-10-23 06:41:00');
INSERT INTO public.stock_movements VALUES (577, 7, 9, 1, 'sale', -2, 190, 'Sale INV-20261023-0003', 'sale', 314, 2, '2026-10-23 06:41:00');
INSERT INTO public.stock_movements VALUES (578, 6, 8, 1, 'sale', -1, 116, 'Sale INV-20261023-0004', 'sale', 315, 2, '2026-10-23 07:53:00');
INSERT INTO public.stock_movements VALUES (579, 16, 18, 1, 'sale', -1, 42, 'Sale INV-20261023-0005', 'sale', 316, 2, '2026-10-23 07:58:00');
INSERT INTO public.stock_movements VALUES (580, 3, 4, 1, 'sale', -1, 102, 'Sale INV-20261023-0006', 'sale', 317, 2, '2026-10-23 08:14:00');
INSERT INTO public.stock_movements VALUES (581, 14, 16, 1, 'sale', -2, 125, 'Sale INV-20261023-0006', 'sale', 317, 2, '2026-10-23 08:14:00');
INSERT INTO public.stock_movements VALUES (582, 11, 13, 1, 'sale', -3, 343, 'Sale INV-20261023-0007', 'sale', 318, 2, '2026-10-23 09:35:00');
INSERT INTO public.stock_movements VALUES (583, 17, 19, 1, 'sale', -1, 104, 'Sale INV-20261023-0007', 'sale', 318, 2, '2026-10-23 09:35:00');
INSERT INTO public.stock_movements VALUES (584, 15, 17, 1, 'sale', -1, 60, 'Sale INV-20261023-0008', 'sale', 319, 2, '2026-10-23 10:50:00');
INSERT INTO public.stock_movements VALUES (585, 5, 7, 1, 'sale', -1, 132, 'Sale INV-20261023-0009', 'sale', 320, 2, '2026-10-23 13:19:00');
INSERT INTO public.stock_movements VALUES (586, 1, 1, 1, 'sale', -7, 654, 'Sale INV-20261023-0010', 'sale', 321, 2, '2026-10-23 13:26:00');
INSERT INTO public.stock_movements VALUES (587, 2, 3, 1, 'sale', -3, 306, 'Sale INV-20261023-0011', 'sale', 322, 2, '2026-10-23 14:37:00');
INSERT INTO public.stock_movements VALUES (588, 10, 12, 1, 'sale', -2, 144, 'Sale INV-20261023-0011', 'sale', 322, 2, '2026-10-23 14:37:00');
INSERT INTO public.stock_movements VALUES (589, 3, 4, 1, 'sale', -1, 101, 'Sale INV-20261024-0001', 'sale', 323, 2, '2026-10-24 06:31:00');
INSERT INTO public.stock_movements VALUES (590, 10, 12, 1, 'sale', -2, 142, 'Sale INV-20261024-0001', 'sale', 323, 2, '2026-10-24 06:31:00');
INSERT INTO public.stock_movements VALUES (591, 5, 7, 1, 'sale', -1, 131, 'Sale INV-20261024-0002', 'sale', 324, 2, '2026-10-24 06:39:00');
INSERT INTO public.stock_movements VALUES (592, 1, 1, 1, 'sale', -5, 649, 'Sale INV-20261024-0003', 'sale', 325, 2, '2026-10-24 07:32:00');
INSERT INTO public.stock_movements VALUES (593, 4, 5, 1, 'sale', -1, 132, 'Sale INV-20261024-0003', 'sale', 325, 2, '2026-10-24 07:32:00');
INSERT INTO public.stock_movements VALUES (594, 9, 11, 1, 'sale', -3, 401, 'Sale INV-20261024-0004', 'sale', 326, 2, '2026-10-24 08:58:00');
INSERT INTO public.stock_movements VALUES (595, 7, 9, 1, 'sale', -2, 188, 'Sale INV-20261024-0005', 'sale', 327, 2, '2026-10-24 09:25:00');
INSERT INTO public.stock_movements VALUES (596, 12, 14, 1, 'sale', -1, 155, 'Sale INV-20261024-0005', 'sale', 327, 2, '2026-10-24 09:25:00');
INSERT INTO public.stock_movements VALUES (597, 11, 13, 1, 'sale', -3, 340, 'Sale INV-20261024-0006', 'sale', 328, 2, '2026-10-24 11:43:00');
INSERT INTO public.stock_movements VALUES (598, 2, 3, 1, 'sale', -3, 303, 'Sale INV-20261024-0006', 'sale', 328, 2, '2026-10-24 11:43:00');
INSERT INTO public.stock_movements VALUES (599, 14, 16, 1, 'sale', -1, 124, 'Sale INV-20261024-0006', 'sale', 328, 2, '2026-10-24 11:43:00');
INSERT INTO public.stock_movements VALUES (600, 17, 19, 1, 'sale', -1, 103, 'Sale INV-20261024-0007', 'sale', 329, 1, '2026-10-24 15:33:00');
INSERT INTO public.stock_movements VALUES (601, 6, 8, 1, 'sale', -1, 115, 'Sale INV-20261024-0008', 'sale', 330, 1, '2026-10-24 15:42:00');
INSERT INTO public.stock_movements VALUES (602, 18, 21, 1, 'sale', -1, 60, 'Sale INV-20261025-0001', 'sale', 331, 2, '2026-10-25 04:30:00');
INSERT INTO public.stock_movements VALUES (603, 12, 14, 1, 'sale', -1, 154, 'Sale INV-20261025-0002', 'sale', 332, 2, '2026-10-25 06:20:00');
INSERT INTO public.stock_movements VALUES (604, 10, 12, 1, 'sale', -1, 141, 'Sale INV-20261025-0002', 'sale', 332, 2, '2026-10-25 06:20:00');
INSERT INTO public.stock_movements VALUES (605, 1, 1, 1, 'sale', -5, 644, 'Sale INV-20261025-0002', 'sale', 332, 2, '2026-10-25 06:20:00');
INSERT INTO public.stock_movements VALUES (606, 2, 3, 1, 'sale', -3, 300, 'Sale INV-20261025-0003', 'sale', 333, 2, '2026-10-25 10:31:00');
INSERT INTO public.stock_movements VALUES (607, 15, 17, 1, 'sale', -1, 59, 'Sale INV-20261025-0004', 'sale', 334, 2, '2026-10-25 11:36:00');
INSERT INTO public.stock_movements VALUES (608, 4, 5, 1, 'sale', -1, 131, 'Sale INV-20261025-0004', 'sale', 334, 2, '2026-10-25 11:36:00');
INSERT INTO public.stock_movements VALUES (609, 6, 8, 1, 'sale', -1, 114, 'Sale INV-20261025-0005', 'sale', 335, 1, '2026-10-25 12:30:00');
INSERT INTO public.stock_movements VALUES (610, 14, 16, 1, 'sale', -1, 123, 'Sale INV-20261025-0005', 'sale', 335, 1, '2026-10-25 12:30:00');
INSERT INTO public.stock_movements VALUES (611, 19, 22, 1, 'sale', -1, 49, 'Sale INV-20261025-0006', 'sale', 336, 2, '2026-10-25 13:02:00');
INSERT INTO public.stock_movements VALUES (612, 7, 9, 1, 'sale', -1, 187, 'Sale INV-20261025-0007', 'sale', 337, 1, '2026-10-25 13:39:00');
INSERT INTO public.stock_movements VALUES (613, 16, 18, 1, 'sale', -1, 41, 'Sale INV-20261025-0007', 'sale', 337, 1, '2026-10-25 13:39:00');
INSERT INTO public.stock_movements VALUES (614, 3, 4, 1, 'sale', -1, 100, 'Sale INV-20261025-0008', 'sale', 338, 2, '2026-10-25 15:39:00');
INSERT INTO public.stock_movements VALUES (615, 11, 13, 1, 'sale', -2, 338, 'Sale INV-20261025-0008', 'sale', 338, 2, '2026-10-25 15:39:00');
INSERT INTO public.stock_movements VALUES (616, 9, 11, 1, 'sale', -3, 398, 'Sale INV-20261025-0008', 'sale', 338, 2, '2026-10-25 15:39:00');
INSERT INTO public.stock_movements VALUES (617, 12, 14, 1, 'sale', -2, 152, 'Sale INV-20261026-0001', 'sale', 339, 2, '2026-10-26 05:32:00');
INSERT INTO public.stock_movements VALUES (618, 14, 16, 1, 'sale', -1, 122, 'Sale INV-20261026-0002', 'sale', 340, 2, '2026-10-26 06:10:00');
INSERT INTO public.stock_movements VALUES (619, 1, 1, 1, 'sale', -7, 637, 'Sale INV-20261026-0002', 'sale', 340, 2, '2026-10-26 06:10:00');
INSERT INTO public.stock_movements VALUES (620, 6, 8, 1, 'sale', -1, 113, 'Sale INV-20261026-0003', 'sale', 341, 2, '2026-10-26 07:48:00');
INSERT INTO public.stock_movements VALUES (621, 15, 17, 1, 'sale', -1, 58, 'Sale INV-20261026-0003', 'sale', 341, 2, '2026-10-26 07:48:00');
INSERT INTO public.stock_movements VALUES (622, 17, 19, 1, 'sale', -1, 102, 'Sale INV-20261026-0004', 'sale', 342, 2, '2026-10-26 09:31:00');
INSERT INTO public.stock_movements VALUES (623, 2, 3, 1, 'sale', -3, 297, 'Sale INV-20261026-0005', 'sale', 343, 2, '2026-10-26 09:39:00');
INSERT INTO public.stock_movements VALUES (624, 10, 12, 1, 'sale', -2, 139, 'Sale INV-20261026-0006', 'sale', 344, 2, '2026-10-26 12:58:00');
INSERT INTO public.stock_movements VALUES (625, 5, 7, 1, 'sale', -1, 130, 'Sale INV-20261026-0007', 'sale', 345, 2, '2026-10-26 14:00:00');
INSERT INTO public.stock_movements VALUES (626, 9, 11, 1, 'sale', -4, 394, 'Sale INV-20261026-0007', 'sale', 345, 2, '2026-10-26 14:00:00');
INSERT INTO public.stock_movements VALUES (627, 7, 9, 1, 'sale', -2, 185, 'Sale INV-20261026-0007', 'sale', 345, 2, '2026-10-26 14:00:00');
INSERT INTO public.stock_movements VALUES (628, 4, 5, 1, 'sale', -1, 130, 'Sale INV-20261026-0008', 'sale', 346, 2, '2026-10-26 14:54:00');
INSERT INTO public.stock_movements VALUES (629, 3, 4, 1, 'sale', -1, 99, 'Sale INV-20261026-0008', 'sale', 346, 2, '2026-10-26 14:54:00');
INSERT INTO public.stock_movements VALUES (630, 11, 13, 1, 'sale', -3, 335, 'Sale INV-20261026-0008', 'sale', 346, 2, '2026-10-26 14:54:00');
INSERT INTO public.stock_movements VALUES (631, 4, 5, 1, 'sale', -2, 128, 'Sale INV-20261027-0001', 'sale', 347, 2, '2026-10-27 04:31:00');
INSERT INTO public.stock_movements VALUES (632, 5, 7, 1, 'sale', -1, 129, 'Sale INV-20261027-0001', 'sale', 347, 2, '2026-10-27 04:31:00');
INSERT INTO public.stock_movements VALUES (633, 1, 1, 1, 'sale', -7, 630, 'Sale INV-20261027-0001', 'sale', 347, 2, '2026-10-27 04:31:00');
INSERT INTO public.stock_movements VALUES (634, 9, 11, 1, 'sale', -4, 390, 'Sale INV-20261027-0002', 'sale', 348, 2, '2026-10-27 04:54:00');
INSERT INTO public.stock_movements VALUES (635, 10, 12, 1, 'sale', -2, 137, 'Sale INV-20261027-0003', 'sale', 349, 2, '2026-10-27 05:16:00');
INSERT INTO public.stock_movements VALUES (636, 12, 14, 1, 'sale', -2, 150, 'Sale INV-20261027-0004', 'sale', 350, 2, '2026-10-27 06:37:00');
INSERT INTO public.stock_movements VALUES (637, 3, 4, 1, 'sale', -1, 98, 'Sale INV-20261027-0005', 'sale', 351, 2, '2026-10-27 06:46:00');
INSERT INTO public.stock_movements VALUES (638, 18, 21, 1, 'sale', -1, 59, 'Sale INV-20261027-0006', 'sale', 352, 2, '2026-10-27 08:27:00');
INSERT INTO public.stock_movements VALUES (639, 16, 18, 1, 'sale', -1, 40, 'Sale INV-20261027-0006', 'sale', 352, 2, '2026-10-27 08:27:00');
INSERT INTO public.stock_movements VALUES (640, 17, 19, 1, 'sale', -1, 101, 'Sale INV-20261027-0007', 'sale', 353, 2, '2026-10-27 10:27:00');
INSERT INTO public.stock_movements VALUES (641, 7, 9, 1, 'sale', -2, 183, 'Sale INV-20261027-0007', 'sale', 353, 2, '2026-10-27 10:27:00');
INSERT INTO public.stock_movements VALUES (642, 11, 13, 1, 'sale', -3, 332, 'Sale INV-20261027-0007', 'sale', 353, 2, '2026-10-27 10:27:00');
INSERT INTO public.stock_movements VALUES (643, 2, 3, 1, 'sale', -3, 294, 'Sale INV-20261027-0008', 'sale', 354, 2, '2026-10-27 10:35:00');
INSERT INTO public.stock_movements VALUES (644, 6, 8, 1, 'sale', -1, 112, 'Sale INV-20261027-0009', 'sale', 355, 2, '2026-10-27 15:16:00');
INSERT INTO public.stock_movements VALUES (645, 14, 16, 1, 'sale', -1, 121, 'Sale INV-20261027-0009', 'sale', 355, 2, '2026-10-27 15:16:00');
INSERT INTO public.stock_movements VALUES (646, 5, 7, 1, 'sale', -2, 127, 'Sale INV-20261028-0001', 'sale', 356, 2, '2026-10-28 04:12:00');
INSERT INTO public.stock_movements VALUES (647, 17, 19, 1, 'sale', -1, 100, 'Sale INV-20261028-0001', 'sale', 356, 2, '2026-10-28 04:12:00');
INSERT INTO public.stock_movements VALUES (648, 9, 11, 1, 'sale', -4, 386, 'Sale INV-20261028-0001', 'sale', 356, 2, '2026-10-28 04:12:00');
INSERT INTO public.stock_movements VALUES (649, 7, 9, 1, 'sale', -2, 181, 'Sale INV-20261028-0002', 'sale', 357, 2, '2026-10-28 05:20:00');
INSERT INTO public.stock_movements VALUES (650, 3, 4, 1, 'sale', -2, 96, 'Sale INV-20261028-0002', 'sale', 357, 2, '2026-10-28 05:20:00');
INSERT INTO public.stock_movements VALUES (651, 4, 5, 1, 'sale', -2, 126, 'Sale INV-20261028-0003', 'sale', 358, 2, '2026-10-28 05:29:00');
INSERT INTO public.stock_movements VALUES (652, 1, 1, 1, 'sale', -7, 623, 'Sale INV-20261028-0004', 'sale', 359, 2, '2026-10-28 06:03:00');
INSERT INTO public.stock_movements VALUES (653, 11, 13, 1, 'sale', -3, 329, 'Sale INV-20261028-0005', 'sale', 360, 2, '2026-10-28 07:17:00');
INSERT INTO public.stock_movements VALUES (654, 10, 12, 1, 'sale', -2, 135, 'Sale INV-20261028-0006', 'sale', 361, 2, '2026-10-28 11:04:00');
INSERT INTO public.stock_movements VALUES (655, 12, 14, 1, 'sale', -2, 148, 'Sale INV-20261028-0007', 'sale', 362, 2, '2026-10-28 13:08:00');
INSERT INTO public.stock_movements VALUES (656, 18, 21, 1, 'sale', -1, 58, 'Sale INV-20261028-0007', 'sale', 362, 2, '2026-10-28 13:08:00');
INSERT INTO public.stock_movements VALUES (657, 6, 8, 1, 'sale', -1, 111, 'Sale INV-20261028-0007', 'sale', 362, 2, '2026-10-28 13:08:00');
INSERT INTO public.stock_movements VALUES (658, 14, 16, 1, 'sale', -2, 119, 'Sale INV-20261028-0008', 'sale', 363, 2, '2026-10-28 14:03:00');
INSERT INTO public.stock_movements VALUES (659, 2, 3, 1, 'sale', -3, 291, 'Sale INV-20261028-0008', 'sale', 363, 2, '2026-10-28 14:03:00');
INSERT INTO public.stock_movements VALUES (660, 16, 18, 1, 'sale', -1, 39, 'Sale INV-20261028-0008', 'sale', 363, 2, '2026-10-28 14:03:00');
INSERT INTO public.stock_movements VALUES (661, 15, 17, 1, 'sale', -1, 57, 'Sale INV-20261028-0009', 'sale', 364, 2, '2026-10-28 14:42:00');
INSERT INTO public.stock_movements VALUES (662, 3, 4, 1, 'sale', -1, 95, 'Sale INV-20261029-0001', 'sale', 365, 2, '2026-10-29 05:07:00');
INSERT INTO public.stock_movements VALUES (663, 15, 17, 1, 'sale', -1, 56, 'Sale INV-20261029-0002', 'sale', 366, 2, '2026-10-29 06:17:00');
INSERT INTO public.stock_movements VALUES (664, 12, 14, 1, 'sale', -1, 147, 'Sale INV-20261029-0003', 'sale', 367, 2, '2026-10-29 06:47:00');
INSERT INTO public.stock_movements VALUES (665, 14, 16, 1, 'sale', -1, 118, 'Sale INV-20261029-0004', 'sale', 368, 1, '2026-10-29 06:57:00');
INSERT INTO public.stock_movements VALUES (666, 18, 21, 1, 'sale', -1, 57, 'Sale INV-20261029-0005', 'sale', 369, 2, '2026-10-29 11:06:00');
INSERT INTO public.stock_movements VALUES (667, 2, 3, 1, 'sale', -3, 288, 'Sale INV-20261029-0005', 'sale', 369, 2, '2026-10-29 11:06:00');
INSERT INTO public.stock_movements VALUES (668, 6, 8, 1, 'sale', -1, 110, 'Sale INV-20261029-0006', 'sale', 370, 2, '2026-10-29 11:47:00');
INSERT INTO public.stock_movements VALUES (669, 11, 13, 1, 'sale', -3, 326, 'Sale INV-20261029-0007', 'sale', 371, 1, '2026-10-29 12:16:00');
INSERT INTO public.stock_movements VALUES (670, 10, 12, 1, 'sale', -2, 133, 'Sale INV-20261029-0007', 'sale', 371, 1, '2026-10-29 12:16:00');
INSERT INTO public.stock_movements VALUES (671, 7, 9, 1, 'sale', -2, 179, 'Sale INV-20261029-0007', 'sale', 371, 1, '2026-10-29 12:16:00');
INSERT INTO public.stock_movements VALUES (672, 5, 7, 1, 'sale', -1, 126, 'Sale INV-20261029-0008', 'sale', 372, 2, '2026-10-29 12:37:00');
INSERT INTO public.stock_movements VALUES (673, 9, 11, 1, 'sale', -4, 382, 'Sale INV-20261029-0008', 'sale', 372, 2, '2026-10-29 12:37:00');
INSERT INTO public.stock_movements VALUES (674, 17, 19, 1, 'sale', -1, 99, 'Sale INV-20261029-0008', 'sale', 372, 2, '2026-10-29 12:37:00');
INSERT INTO public.stock_movements VALUES (675, 1, 1, 1, 'sale', -7, 616, 'Sale INV-20261029-0009', 'sale', 373, 2, '2026-10-29 14:08:00');
INSERT INTO public.stock_movements VALUES (676, 4, 5, 1, 'sale', -2, 124, 'Sale INV-20261029-0009', 'sale', 373, 2, '2026-10-29 14:08:00');
INSERT INTO public.stock_movements VALUES (677, 13, 15, 1, 'sale', -1, 15, 'Sale INV-20261029-0009', 'sale', 373, 2, '2026-10-29 14:08:00');
INSERT INTO public.stock_movements VALUES (678, 14, 16, 1, 'sale', -1, 117, 'Sale INV-20261030-0001', 'sale', 374, 2, '2026-10-30 04:58:00');
INSERT INTO public.stock_movements VALUES (679, 4, 5, 1, 'sale', -1, 123, 'Sale INV-20261030-0002', 'sale', 375, 2, '2026-10-30 05:05:00');
INSERT INTO public.stock_movements VALUES (680, 3, 4, 1, 'sale', -2, 93, 'Sale INV-20261030-0002', 'sale', 375, 2, '2026-10-30 05:05:00');
INSERT INTO public.stock_movements VALUES (681, 9, 11, 1, 'sale', -4, 378, 'Sale INV-20261030-0002', 'sale', 375, 2, '2026-10-30 05:05:00');
INSERT INTO public.stock_movements VALUES (682, 5, 7, 1, 'sale', -1, 125, 'Sale INV-20261030-0003', 'sale', 376, 2, '2026-10-30 09:51:00');
INSERT INTO public.stock_movements VALUES (683, 15, 17, 1, 'sale', -1, 55, 'Sale INV-20261030-0004', 'sale', 377, 2, '2026-10-30 11:08:00');
INSERT INTO public.stock_movements VALUES (684, 11, 13, 1, 'sale', -3, 323, 'Sale INV-20261030-0004', 'sale', 377, 2, '2026-10-30 11:08:00');
INSERT INTO public.stock_movements VALUES (685, 1, 1, 1, 'sale', -7, 609, 'Sale INV-20261030-0005', 'sale', 378, 2, '2026-10-30 13:34:00');
INSERT INTO public.stock_movements VALUES (686, 6, 8, 1, 'sale', -1, 109, 'Sale INV-20261030-0005', 'sale', 378, 2, '2026-10-30 13:34:00');
INSERT INTO public.stock_movements VALUES (687, 10, 12, 1, 'sale', -2, 131, 'Sale INV-20261030-0006', 'sale', 379, 2, '2026-10-30 15:11:00');
INSERT INTO public.stock_movements VALUES (688, 7, 9, 1, 'sale', -2, 177, 'Sale INV-20261030-0006', 'sale', 379, 2, '2026-10-30 15:11:00');
INSERT INTO public.stock_movements VALUES (689, 17, 19, 1, 'sale', -1, 98, 'Sale INV-20261030-0007', 'sale', 380, 2, '2026-10-30 15:33:00');
INSERT INTO public.stock_movements VALUES (690, 2, 3, 1, 'sale', -3, 285, 'Sale INV-20261030-0007', 'sale', 380, 2, '2026-10-30 15:33:00');
INSERT INTO public.stock_movements VALUES (691, 12, 14, 1, 'sale', -2, 145, 'Sale INV-20261030-0008', 'sale', 381, 2, '2026-10-30 15:37:00');
INSERT INTO public.stock_movements VALUES (692, 19, 22, 1, 'sale', -1, 48, 'Sale INV-20261030-0008', 'sale', 381, 2, '2026-10-30 15:37:00');
INSERT INTO public.stock_movements VALUES (693, 14, 16, 1, 'sale', -1, 116, 'Sale INV-20261031-0001', 'sale', 382, 2, '2026-10-31 04:04:00');
INSERT INTO public.stock_movements VALUES (694, 12, 14, 1, 'sale', -1, 144, 'Sale INV-20261031-0002', 'sale', 383, 2, '2026-10-31 04:55:00');
INSERT INTO public.stock_movements VALUES (695, 4, 5, 1, 'sale', -1, 122, 'Sale INV-20261031-0002', 'sale', 383, 2, '2026-10-31 04:55:00');
INSERT INTO public.stock_movements VALUES (696, 1, 1, 1, 'sale', -6, 603, 'Sale INV-20261031-0002', 'sale', 383, 2, '2026-10-31 04:55:00');
INSERT INTO public.stock_movements VALUES (697, 19, 22, 1, 'sale', -1, 47, 'Sale INV-20261031-0003', 'sale', 384, 2, '2026-10-31 05:22:00');
INSERT INTO public.stock_movements VALUES (698, 2, 3, 1, 'sale', -2, 283, 'Sale INV-20261031-0004', 'sale', 385, 2, '2026-10-31 07:19:00');
INSERT INTO public.stock_movements VALUES (699, 10, 12, 1, 'sale', -2, 129, 'Sale INV-20261031-0004', 'sale', 385, 2, '2026-10-31 07:19:00');
INSERT INTO public.stock_movements VALUES (700, 3, 4, 1, 'sale', -1, 92, 'Sale INV-20261031-0004', 'sale', 385, 2, '2026-10-31 07:19:00');
INSERT INTO public.stock_movements VALUES (701, 7, 9, 1, 'sale', -2, 175, 'Sale INV-20261031-0005', 'sale', 386, 1, '2026-10-31 10:53:00');
INSERT INTO public.stock_movements VALUES (702, 5, 7, 1, 'sale', -1, 124, 'Sale INV-20261031-0005', 'sale', 386, 1, '2026-10-31 10:53:00');
INSERT INTO public.stock_movements VALUES (703, 18, 21, 1, 'sale', -1, 56, 'Sale INV-20261031-0005', 'sale', 386, 1, '2026-10-31 10:53:00');
INSERT INTO public.stock_movements VALUES (704, 6, 8, 1, 'sale', -1, 108, 'Sale INV-20261031-0006', 'sale', 387, 2, '2026-10-31 12:21:00');
INSERT INTO public.stock_movements VALUES (705, 17, 19, 1, 'sale', -1, 97, 'Sale INV-20261031-0007', 'sale', 388, 2, '2026-10-31 13:43:00');
INSERT INTO public.stock_movements VALUES (706, 9, 11, 1, 'sale', -3, 375, 'Sale INV-20261031-0007', 'sale', 388, 2, '2026-10-31 13:43:00');
INSERT INTO public.stock_movements VALUES (707, 11, 13, 1, 'sale', -2, 321, 'Sale INV-20261031-0007', 'sale', 388, 2, '2026-10-31 13:43:00');
INSERT INTO public.stock_movements VALUES (708, 2, 3, 1, 'sale', -3, 280, 'Sale INV-20261101-0001', 'sale', 389, 2, '2026-11-01 04:49:00');
INSERT INTO public.stock_movements VALUES (709, 6, 8, 1, 'sale', -1, 107, 'Sale INV-20261101-0002', 'sale', 390, 2, '2026-11-01 05:56:00');
INSERT INTO public.stock_movements VALUES (710, 16, 18, 1, 'sale', -1, 38, 'Sale INV-20261101-0002', 'sale', 390, 2, '2026-11-01 05:56:00');
INSERT INTO public.stock_movements VALUES (711, 1, 1, 1, 'sale', -6, 597, 'Sale INV-20261101-0003', 'sale', 391, 2, '2026-11-01 06:06:00');
INSERT INTO public.stock_movements VALUES (712, 9, 11, 1, 'sale', -3, 372, 'Sale INV-20261101-0004', 'sale', 392, 1, '2026-11-01 07:49:00');
INSERT INTO public.stock_movements VALUES (713, 7, 9, 1, 'sale', -1, 174, 'Sale INV-20261101-0005', 'sale', 393, 2, '2026-11-01 11:08:00');
INSERT INTO public.stock_movements VALUES (714, 12, 14, 1, 'sale', -1, 143, 'Sale INV-20261101-0006', 'sale', 394, 2, '2026-11-01 11:10:00');
INSERT INTO public.stock_movements VALUES (715, 3, 4, 1, 'sale', -1, 91, 'Sale INV-20261101-0006', 'sale', 394, 2, '2026-11-01 11:10:00');
INSERT INTO public.stock_movements VALUES (716, 18, 21, 1, 'sale', -1, 55, 'Sale INV-20261101-0007', 'sale', 395, 2, '2026-11-01 12:05:00');
INSERT INTO public.stock_movements VALUES (717, 4, 5, 1, 'sale', -1, 121, 'Sale INV-20261101-0007', 'sale', 395, 2, '2026-11-01 12:05:00');
INSERT INTO public.stock_movements VALUES (718, 11, 13, 1, 'sale', -2, 319, 'Sale INV-20261101-0008', 'sale', 396, 2, '2026-11-01 12:55:00');
INSERT INTO public.stock_movements VALUES (719, 10, 12, 1, 'sale', -2, 127, 'Sale INV-20261101-0008', 'sale', 396, 2, '2026-11-01 12:55:00');
INSERT INTO public.stock_movements VALUES (720, 15, 17, 1, 'sale', -1, 54, 'Sale INV-20261101-0009', 'sale', 397, 2, '2026-11-01 13:07:00');
INSERT INTO public.stock_movements VALUES (721, 5, 7, 1, 'sale', -1, 123, 'Sale INV-20261101-0009', 'sale', 397, 2, '2026-11-01 13:07:00');
INSERT INTO public.stock_movements VALUES (722, 14, 16, 1, 'sale', -1, 115, 'Sale INV-20261101-0010', 'sale', 398, 2, '2026-11-01 13:21:00');
INSERT INTO public.stock_movements VALUES (723, 7, 9, 1, 'sale', -2, 172, 'Sale INV-20261102-0001', 'sale', 399, 2, '2026-11-02 05:46:00');
INSERT INTO public.stock_movements VALUES (724, 2, 3, 1, 'sale', -3, 277, 'Sale INV-20261102-0002', 'sale', 400, 2, '2026-11-02 05:55:00');
INSERT INTO public.stock_movements VALUES (725, 14, 16, 1, 'sale', -1, 114, 'Sale INV-20261102-0003', 'sale', 401, 1, '2026-11-02 07:05:00');
INSERT INTO public.stock_movements VALUES (726, 12, 14, 1, 'sale', -1, 142, 'Sale INV-20261102-0003', 'sale', 401, 1, '2026-11-02 07:05:00');
INSERT INTO public.stock_movements VALUES (727, 6, 8, 1, 'sale', -1, 106, 'Sale INV-20261102-0003', 'sale', 401, 1, '2026-11-02 07:05:00');
INSERT INTO public.stock_movements VALUES (728, 17, 19, 1, 'sale', -1, 96, 'Sale INV-20261102-0004', 'sale', 402, 2, '2026-11-02 08:27:00');
INSERT INTO public.stock_movements VALUES (729, 3, 4, 1, 'sale', -2, 89, 'Sale INV-20261102-0005', 'sale', 403, 2, '2026-11-02 09:50:00');
INSERT INTO public.stock_movements VALUES (730, 9, 11, 1, 'sale', -4, 368, 'Sale INV-20261102-0005', 'sale', 403, 2, '2026-11-02 09:50:00');
INSERT INTO public.stock_movements VALUES (731, 4, 5, 1, 'sale', -2, 119, 'Sale INV-20261102-0006', 'sale', 404, 2, '2026-11-02 10:06:00');
INSERT INTO public.stock_movements VALUES (732, 16, 18, 1, 'sale', -1, 37, 'Sale INV-20261102-0006', 'sale', 404, 2, '2026-11-02 10:06:00');
INSERT INTO public.stock_movements VALUES (733, 5, 7, 1, 'sale', -1, 122, 'Sale INV-20261102-0007', 'sale', 405, 2, '2026-11-02 12:14:00');
INSERT INTO public.stock_movements VALUES (734, 11, 13, 1, 'sale', -3, 316, 'Sale INV-20261102-0008', 'sale', 406, 2, '2026-11-02 15:46:00');
INSERT INTO public.stock_movements VALUES (735, 10, 12, 1, 'sale', -2, 125, 'Sale INV-20261102-0008', 'sale', 406, 2, '2026-11-02 15:46:00');
INSERT INTO public.stock_movements VALUES (736, 1, 1, 1, 'sale', -7, 590, 'Sale INV-20261102-0008', 'sale', 406, 2, '2026-11-02 15:46:00');
INSERT INTO public.stock_movements VALUES (737, 12, 14, 1, 'sale', -2, 140, 'Sale INV-20261103-0001', 'sale', 407, 2, '2026-11-03 04:46:00');
INSERT INTO public.stock_movements VALUES (738, 5, 7, 1, 'sale', -1, 121, 'Sale INV-20261103-0002', 'sale', 408, 2, '2026-11-03 05:30:00');
INSERT INTO public.stock_movements VALUES (739, 7, 9, 1, 'sale', -2, 170, 'Sale INV-20261103-0002', 'sale', 408, 2, '2026-11-03 05:30:00');
INSERT INTO public.stock_movements VALUES (740, 15, 17, 1, 'sale', -1, 53, 'Sale INV-20261103-0002', 'sale', 408, 2, '2026-11-03 05:30:00');
INSERT INTO public.stock_movements VALUES (741, 11, 13, 1, 'sale', -3, 313, 'Sale INV-20261103-0003', 'sale', 409, 1, '2026-11-03 05:45:00');
INSERT INTO public.stock_movements VALUES (742, 6, 8, 1, 'sale', -1, 105, 'Sale INV-20261103-0004', 'sale', 410, 2, '2026-11-03 10:52:00');
INSERT INTO public.stock_movements VALUES (743, 4, 5, 1, 'sale', -1, 118, 'Sale INV-20261103-0004', 'sale', 410, 2, '2026-11-03 10:52:00');
INSERT INTO public.stock_movements VALUES (744, 1, 1, 1, 'sale', -7, 583, 'Sale INV-20261103-0004', 'sale', 410, 2, '2026-11-03 10:52:00');
INSERT INTO public.stock_movements VALUES (745, 14, 16, 1, 'sale', -1, 113, 'Sale INV-20261103-0005', 'sale', 411, 1, '2026-11-03 11:43:00');
INSERT INTO public.stock_movements VALUES (746, 9, 11, 1, 'sale', -4, 364, 'Sale INV-20261103-0005', 'sale', 411, 1, '2026-11-03 11:43:00');
INSERT INTO public.stock_movements VALUES (747, 17, 19, 1, 'sale', -1, 95, 'Sale INV-20261103-0006', 'sale', 412, 2, '2026-11-03 11:45:00');
INSERT INTO public.stock_movements VALUES (748, 19, 22, 1, 'sale', -1, 46, 'Sale INV-20261103-0007', 'sale', 413, 2, '2026-11-03 14:18:00');
INSERT INTO public.stock_movements VALUES (749, 10, 12, 1, 'sale', -2, 123, 'Sale INV-20261103-0008', 'sale', 414, 2, '2026-11-03 14:48:00');
INSERT INTO public.stock_movements VALUES (750, 3, 4, 1, 'sale', -1, 88, 'Sale INV-20261103-0008', 'sale', 414, 2, '2026-11-03 14:48:00');
INSERT INTO public.stock_movements VALUES (751, 2, 3, 1, 'sale', -3, 274, 'Sale INV-20261103-0009', 'sale', 415, 1, '2026-11-03 15:10:00');
INSERT INTO public.stock_movements VALUES (752, 6, 8, 1, 'sale', -1, 104, 'Sale INV-20261104-0001', 'sale', 416, 2, '2026-11-04 05:46:00');
INSERT INTO public.stock_movements VALUES (753, 10, 12, 1, 'sale', -2, 121, 'Sale INV-20261104-0002', 'sale', 417, 2, '2026-11-04 05:58:00');
INSERT INTO public.stock_movements VALUES (754, 1, 1, 1, 'sale', -7, 576, 'Sale INV-20261104-0002', 'sale', 417, 2, '2026-11-04 05:58:00');
INSERT INTO public.stock_movements VALUES (755, 12, 14, 1, 'sale', -2, 138, 'Sale INV-20261104-0003', 'sale', 418, 2, '2026-11-04 07:25:00');
INSERT INTO public.stock_movements VALUES (756, 4, 5, 1, 'sale', -2, 116, 'Sale INV-20261104-0004', 'sale', 419, 2, '2026-11-04 09:01:00');
INSERT INTO public.stock_movements VALUES (757, 5, 7, 1, 'sale', -1, 120, 'Sale INV-20261104-0004', 'sale', 419, 2, '2026-11-04 09:01:00');
INSERT INTO public.stock_movements VALUES (758, 11, 13, 1, 'sale', -3, 310, 'Sale INV-20261104-0005', 'sale', 420, 2, '2026-11-04 11:08:00');
INSERT INTO public.stock_movements VALUES (759, 17, 19, 1, 'sale', -1, 94, 'Sale INV-20261104-0005', 'sale', 420, 2, '2026-11-04 11:08:00');
INSERT INTO public.stock_movements VALUES (760, 2, 3, 1, 'sale', -3, 271, 'Sale INV-20261104-0005', 'sale', 420, 2, '2026-11-04 11:08:00');
INSERT INTO public.stock_movements VALUES (761, 14, 16, 1, 'sale', -1, 112, 'Sale INV-20261104-0006', 'sale', 421, 2, '2026-11-04 15:05:00');
INSERT INTO public.stock_movements VALUES (762, 9, 11, 1, 'sale', -4, 360, 'Sale INV-20261104-0007', 'sale', 422, 2, '2026-11-04 15:30:00');
INSERT INTO public.stock_movements VALUES (763, 3, 4, 1, 'sale', -1, 87, 'Sale INV-20261104-0007', 'sale', 422, 2, '2026-11-04 15:30:00');
INSERT INTO public.stock_movements VALUES (764, 15, 17, 1, 'sale', -1, 52, 'Sale INV-20261104-0008', 'sale', 423, 2, '2026-11-04 15:58:00');
INSERT INTO public.stock_movements VALUES (765, 7, 9, 1, 'sale', -2, 168, 'Sale INV-20261104-0008', 'sale', 423, 2, '2026-11-04 15:58:00');
INSERT INTO public.stock_movements VALUES (766, 17, 19, 1, 'sale', -1, 93, 'Sale INV-20261105-0001', 'sale', 424, 2, '2026-11-05 04:40:00');
INSERT INTO public.stock_movements VALUES (767, 6, 8, 1, 'sale', -1, 103, 'Sale INV-20261105-0002', 'sale', 425, 2, '2026-11-05 06:44:00');
INSERT INTO public.stock_movements VALUES (768, 11, 13, 1, 'sale', -3, 307, 'Sale INV-20261105-0003', 'sale', 426, 1, '2026-11-05 07:18:00');
INSERT INTO public.stock_movements VALUES (769, 9, 11, 1, 'sale', -4, 356, 'Sale INV-20261105-0004', 'sale', 427, 2, '2026-11-05 08:06:00');
INSERT INTO public.stock_movements VALUES (770, 2, 3, 1, 'sale', -3, 268, 'Sale INV-20261105-0005', 'sale', 428, 2, '2026-11-05 08:17:00');
INSERT INTO public.stock_movements VALUES (771, 4, 5, 1, 'sale', -2, 114, 'Sale INV-20261105-0006', 'sale', 429, 2, '2026-11-05 11:05:00');
INSERT INTO public.stock_movements VALUES (772, 15, 17, 1, 'sale', -1, 51, 'Sale INV-20261105-0007', 'sale', 430, 2, '2026-11-05 12:22:00');
INSERT INTO public.stock_movements VALUES (773, 1, 1, 1, 'sale', -7, 569, 'Sale INV-20261105-0007', 'sale', 430, 2, '2026-11-05 12:22:00');
INSERT INTO public.stock_movements VALUES (774, 3, 4, 1, 'sale', -2, 85, 'Sale INV-20261105-0008', 'sale', 431, 2, '2026-11-05 12:46:00');
INSERT INTO public.stock_movements VALUES (775, 5, 7, 1, 'sale', -2, 118, 'Sale INV-20261105-0009', 'sale', 432, 2, '2026-11-05 12:58:00');
INSERT INTO public.stock_movements VALUES (776, 14, 16, 1, 'sale', -1, 111, 'Sale INV-20261105-0009', 'sale', 432, 2, '2026-11-05 12:58:00');
INSERT INTO public.stock_movements VALUES (777, 10, 12, 1, 'sale', -2, 119, 'Sale INV-20261105-0010', 'sale', 433, 2, '2026-11-05 13:34:00');
INSERT INTO public.stock_movements VALUES (778, 12, 14, 1, 'sale', -2, 136, 'Sale INV-20261105-0010', 'sale', 433, 2, '2026-11-05 13:34:00');
INSERT INTO public.stock_movements VALUES (779, 13, 15, 1, 'sale', -1, 14, 'Sale INV-20261105-0010', 'sale', 433, 2, '2026-11-05 13:34:00');
INSERT INTO public.stock_movements VALUES (780, 18, 21, 1, 'sale', -1, 54, 'Sale INV-20261105-0011', 'sale', 434, 2, '2026-11-05 14:48:00');
INSERT INTO public.stock_movements VALUES (781, 7, 9, 1, 'sale', -2, 166, 'Sale INV-20261105-0012', 'sale', 435, 2, '2026-11-05 15:19:00');
INSERT INTO public.stock_movements VALUES (782, 2, 3, 1, 'sale', -3, 265, 'Sale INV-20261106-0001', 'sale', 436, 1, '2026-11-06 04:11:00');
INSERT INTO public.stock_movements VALUES (783, 12, 14, 1, 'sale', -1, 135, 'Sale INV-20261106-0001', 'sale', 436, 1, '2026-11-06 04:11:00');
INSERT INTO public.stock_movements VALUES (784, 19, 22, 1, 'sale', -1, 45, 'Sale INV-20261106-0002', 'sale', 437, 2, '2026-11-06 11:41:00');
INSERT INTO public.stock_movements VALUES (785, 11, 13, 1, 'sale', -3, 304, 'Sale INV-20261106-0002', 'sale', 437, 2, '2026-11-06 11:41:00');
INSERT INTO public.stock_movements VALUES (786, 5, 7, 1, 'sale', -2, 116, 'Sale INV-20261106-0002', 'sale', 437, 2, '2026-11-06 11:41:00');
INSERT INTO public.stock_movements VALUES (787, 10, 12, 1, 'sale', -2, 117, 'Sale INV-20261106-0003', 'sale', 438, 1, '2026-11-06 11:50:00');
INSERT INTO public.stock_movements VALUES (788, 14, 16, 1, 'sale', -1, 110, 'Sale INV-20261106-0004', 'sale', 439, 2, '2026-11-06 12:05:00');
INSERT INTO public.stock_movements VALUES (789, 9, 11, 1, 'sale', -4, 352, 'Sale INV-20261106-0005', 'sale', 440, 2, '2026-11-06 13:07:00');
INSERT INTO public.stock_movements VALUES (790, 1, 1, 1, 'sale', -7, 562, 'Sale INV-20261106-0006', 'sale', 441, 2, '2026-11-06 13:10:00');
INSERT INTO public.stock_movements VALUES (791, 6, 8, 1, 'sale', -1, 102, 'Sale INV-20261106-0007', 'sale', 442, 2, '2026-11-06 13:31:00');
INSERT INTO public.stock_movements VALUES (792, 3, 4, 1, 'sale', -1, 84, 'Sale INV-20261106-0007', 'sale', 442, 2, '2026-11-06 13:31:00');
INSERT INTO public.stock_movements VALUES (793, 7, 9, 1, 'sale', -2, 164, 'Sale INV-20261106-0008', 'sale', 443, 2, '2026-11-06 14:21:00');
INSERT INTO public.stock_movements VALUES (794, 15, 17, 1, 'sale', -1, 50, 'Sale INV-20261106-0008', 'sale', 443, 2, '2026-11-06 14:21:00');
INSERT INTO public.stock_movements VALUES (795, 18, 21, 1, 'sale', -1, 53, 'Sale INV-20261106-0009', 'sale', 444, 2, '2026-11-06 14:49:00');
INSERT INTO public.stock_movements VALUES (796, 4, 5, 1, 'sale', -1, 113, 'Sale INV-20261106-0009', 'sale', 444, 2, '2026-11-06 14:49:00');
INSERT INTO public.stock_movements VALUES (797, 17, 19, 1, 'sale', -1, 92, 'Sale INV-20261106-0010', 'sale', 445, 2, '2026-11-06 15:57:00');
INSERT INTO public.stock_movements VALUES (798, 4, 5, 1, 'sale', -1, 112, 'Sale INV-20261107-0001', 'sale', 446, 1, '2026-11-07 05:17:00');
INSERT INTO public.stock_movements VALUES (799, 9, 11, 1, 'sale', -3, 349, 'Sale INV-20261107-0002', 'sale', 447, 2, '2026-11-07 08:47:00');
INSERT INTO public.stock_movements VALUES (800, 14, 16, 1, 'sale', -1, 109, 'Sale INV-20261107-0003', 'sale', 448, 2, '2026-11-07 09:20:00');
INSERT INTO public.stock_movements VALUES (801, 7, 9, 1, 'sale', -2, 162, 'Sale INV-20261107-0004', 'sale', 449, 2, '2026-11-07 09:25:00');
INSERT INTO public.stock_movements VALUES (802, 12, 14, 1, 'sale', -1, 134, 'Sale INV-20261107-0005', 'sale', 450, 2, '2026-11-07 10:07:00');
INSERT INTO public.stock_movements VALUES (803, 3, 4, 1, 'sale', -1, 83, 'Sale INV-20261107-0005', 'sale', 450, 2, '2026-11-07 10:07:00');
INSERT INTO public.stock_movements VALUES (804, 6, 8, 1, 'sale', -1, 101, 'Sale INV-20261107-0005', 'sale', 450, 2, '2026-11-07 10:07:00');
INSERT INTO public.stock_movements VALUES (805, 1, 1, 1, 'sale', -5, 557, 'Sale INV-20261107-0006', 'sale', 451, 2, '2026-11-07 10:08:00');
INSERT INTO public.stock_movements VALUES (806, 10, 12, 1, 'sale', -2, 115, 'Sale INV-20261107-0006', 'sale', 451, 2, '2026-11-07 10:08:00');
INSERT INTO public.stock_movements VALUES (807, 11, 13, 1, 'sale', -3, 301, 'Sale INV-20261107-0007', 'sale', 452, 2, '2026-11-07 13:39:00');
INSERT INTO public.stock_movements VALUES (808, 17, 19, 1, 'sale', -1, 91, 'Sale INV-20261107-0008', 'sale', 453, 2, '2026-11-07 14:04:00');
INSERT INTO public.stock_movements VALUES (809, 5, 7, 1, 'sale', -1, 115, 'Sale INV-20261107-0008', 'sale', 453, 2, '2026-11-07 14:04:00');
INSERT INTO public.stock_movements VALUES (810, 2, 3, 1, 'sale', -3, 262, 'Sale INV-20261107-0008', 'sale', 453, 2, '2026-11-07 14:04:00');
INSERT INTO public.stock_movements VALUES (811, 7, 9, 1, 'sale', -1, 161, 'Sale INV-20261108-0001', 'sale', 454, 2, '2026-11-08 05:45:00');
INSERT INTO public.stock_movements VALUES (812, 6, 8, 1, 'sale', -1, 100, 'Sale INV-20261108-0001', 'sale', 454, 2, '2026-11-08 05:45:00');
INSERT INTO public.stock_movements VALUES (813, 10, 12, 1, 'sale', -2, 113, 'Sale INV-20261108-0002', 'sale', 455, 2, '2026-11-08 06:49:00');
INSERT INTO public.stock_movements VALUES (814, 2, 3, 1, 'sale', -2, 260, 'Sale INV-20261108-0003', 'sale', 456, 2, '2026-11-08 07:57:00');
INSERT INTO public.stock_movements VALUES (815, 5, 7, 1, 'sale', -1, 114, 'Sale INV-20261108-0003', 'sale', 456, 2, '2026-11-08 07:57:00');
INSERT INTO public.stock_movements VALUES (816, 1, 1, 1, 'sale', -5, 552, 'Sale INV-20261108-0003', 'sale', 456, 2, '2026-11-08 07:57:00');
INSERT INTO public.stock_movements VALUES (817, 12, 14, 1, 'sale', -1, 133, 'Sale INV-20261108-0004', 'sale', 457, 1, '2026-11-08 10:37:00');
INSERT INTO public.stock_movements VALUES (818, 4, 5, 1, 'sale', -1, 111, 'Sale INV-20261108-0004', 'sale', 457, 1, '2026-11-08 10:37:00');
INSERT INTO public.stock_movements VALUES (819, 9, 11, 1, 'sale', -3, 346, 'Sale INV-20261108-0005', 'sale', 458, 2, '2026-11-08 12:18:00');
INSERT INTO public.stock_movements VALUES (820, 3, 4, 1, 'sale', -1, 82, 'Sale INV-20261108-0005', 'sale', 458, 2, '2026-11-08 12:18:00');
INSERT INTO public.stock_movements VALUES (821, 14, 16, 1, 'sale', -1, 108, 'Sale INV-20261108-0006', 'sale', 459, 2, '2026-11-08 12:49:00');
INSERT INTO public.stock_movements VALUES (822, 19, 22, 1, 'sale', -1, 44, 'Sale INV-20261108-0007', 'sale', 460, 2, '2026-11-08 13:52:00');
INSERT INTO public.stock_movements VALUES (823, 11, 13, 1, 'sale', -2, 299, 'Sale INV-20261108-0007', 'sale', 460, 2, '2026-11-08 13:52:00');
INSERT INTO public.stock_movements VALUES (824, 5, 7, 1, 'sale', -1, 113, 'Sale INV-20261109-0001', 'sale', 461, 2, '2026-11-09 06:33:00');
INSERT INTO public.stock_movements VALUES (825, 16, 18, 1, 'sale', -1, 36, 'Sale INV-20261109-0001', 'sale', 461, 2, '2026-11-09 06:33:00');
INSERT INTO public.stock_movements VALUES (826, 18, 21, 1, 'sale', -1, 52, 'Sale INV-20261109-0001', 'sale', 461, 2, '2026-11-09 06:33:00');
INSERT INTO public.stock_movements VALUES (827, 17, 19, 1, 'sale', -1, 90, 'Sale INV-20261109-0002', 'sale', 462, 2, '2026-11-09 06:51:00');
INSERT INTO public.stock_movements VALUES (828, 7, 9, 1, 'sale', -2, 159, 'Sale INV-20261109-0002', 'sale', 462, 2, '2026-11-09 06:51:00');
INSERT INTO public.stock_movements VALUES (829, 1, 1, 1, 'sale', -7, 545, 'Sale INV-20261109-0003', 'sale', 463, 2, '2026-11-09 07:54:00');
INSERT INTO public.stock_movements VALUES (830, 12, 14, 1, 'sale', -2, 131, 'Sale INV-20261109-0004', 'sale', 464, 2, '2026-11-09 07:55:00');
INSERT INTO public.stock_movements VALUES (831, 3, 4, 1, 'sale', -1, 81, 'Sale INV-20261109-0005', 'sale', 465, 2, '2026-11-09 13:04:00');
INSERT INTO public.stock_movements VALUES (832, 10, 12, 1, 'sale', -2, 111, 'Sale INV-20261109-0006', 'sale', 466, 2, '2026-11-09 14:15:00');
INSERT INTO public.stock_movements VALUES (833, 14, 16, 1, 'sale', -2, 106, 'Sale INV-20261109-0006', 'sale', 466, 2, '2026-11-09 14:15:00');
INSERT INTO public.stock_movements VALUES (834, 9, 11, 1, 'sale', -4, 342, 'Sale INV-20261109-0006', 'sale', 466, 2, '2026-11-09 14:15:00');
INSERT INTO public.stock_movements VALUES (835, 2, 3, 1, 'sale', -3, 257, 'Sale INV-20261109-0007', 'sale', 467, 2, '2026-11-09 14:21:00');
INSERT INTO public.stock_movements VALUES (836, 4, 5, 1, 'sale', -2, 109, 'Sale INV-20261109-0007', 'sale', 467, 2, '2026-11-09 14:21:00');
INSERT INTO public.stock_movements VALUES (837, 6, 8, 1, 'sale', -1, 99, 'Sale INV-20261109-0007', 'sale', 467, 2, '2026-11-09 14:21:00');
INSERT INTO public.stock_movements VALUES (838, 11, 13, 1, 'sale', -3, 296, 'Sale INV-20261109-0008', 'sale', 468, 2, '2026-11-09 15:34:00');
INSERT INTO public.stock_movements VALUES (839, 6, 8, 1, 'sale', -1, 98, 'Sale INV-20261110-0001', 'sale', 469, 2, '2026-11-10 05:33:00');
INSERT INTO public.stock_movements VALUES (840, 11, 13, 1, 'sale', -3, 293, 'Sale INV-20261110-0002', 'sale', 470, 2, '2026-11-10 07:03:00');
INSERT INTO public.stock_movements VALUES (841, 3, 4, 1, 'sale', -1, 80, 'Sale INV-20261110-0002', 'sale', 470, 2, '2026-11-10 07:03:00');
INSERT INTO public.stock_movements VALUES (842, 5, 7, 1, 'sale', -2, 111, 'Sale INV-20261110-0002', 'sale', 470, 2, '2026-11-10 07:03:00');
INSERT INTO public.stock_movements VALUES (843, 4, 5, 1, 'sale', -1, 108, 'Sale INV-20261110-0003', 'sale', 471, 2, '2026-11-10 08:29:00');
INSERT INTO public.stock_movements VALUES (844, 14, 16, 1, 'sale', -2, 104, 'Sale INV-20261110-0004', 'sale', 472, 2, '2026-11-10 10:47:00');
INSERT INTO public.stock_movements VALUES (845, 9, 11, 1, 'sale', -4, 338, 'Sale INV-20261110-0004', 'sale', 472, 2, '2026-11-10 10:47:00');
INSERT INTO public.stock_movements VALUES (846, 2, 3, 1, 'sale', -3, 254, 'Sale INV-20261110-0005', 'sale', 473, 2, '2026-11-10 11:37:00');
INSERT INTO public.stock_movements VALUES (847, 17, 19, 1, 'sale', -1, 89, 'Sale INV-20261110-0006', 'sale', 474, 2, '2026-11-10 13:23:00');
INSERT INTO public.stock_movements VALUES (848, 18, 21, 1, 'sale', -1, 51, 'Sale INV-20261110-0006', 'sale', 474, 2, '2026-11-10 13:23:00');
INSERT INTO public.stock_movements VALUES (849, 19, 22, 1, 'sale', -1, 43, 'Sale INV-20261110-0007', 'sale', 475, 2, '2026-11-10 14:26:00');
INSERT INTO public.stock_movements VALUES (850, 10, 12, 1, 'sale', -2, 109, 'Sale INV-20261110-0007', 'sale', 475, 2, '2026-11-10 14:26:00');
INSERT INTO public.stock_movements VALUES (851, 12, 14, 1, 'sale', -1, 130, 'Sale INV-20261110-0008', 'sale', 476, 2, '2026-11-10 14:28:00');
INSERT INTO public.stock_movements VALUES (852, 7, 9, 1, 'sale', -2, 157, 'Sale INV-20261110-0008', 'sale', 476, 2, '2026-11-10 14:28:00');
INSERT INTO public.stock_movements VALUES (853, 1, 1, 1, 'sale', -7, 538, 'Sale INV-20261110-0008', 'sale', 476, 2, '2026-11-10 14:28:00');
INSERT INTO public.stock_movements VALUES (854, 17, 19, 1, 'sale', -1, 88, 'Sale INV-20261111-0001', 'sale', 477, 2, '2026-11-11 05:09:00');
INSERT INTO public.stock_movements VALUES (855, 12, 14, 1, 'sale', -1, 129, 'Sale INV-20261111-0001', 'sale', 477, 2, '2026-11-11 05:09:00');
INSERT INTO public.stock_movements VALUES (856, 7, 9, 1, 'sale', -2, 155, 'Sale INV-20261111-0002', 'sale', 478, 2, '2026-11-11 08:14:00');
INSERT INTO public.stock_movements VALUES (857, 16, 18, 1, 'sale', -1, 35, 'Sale INV-20261111-0002', 'sale', 478, 2, '2026-11-11 08:14:00');
INSERT INTO public.stock_movements VALUES (858, 6, 8, 1, 'sale', -1, 97, 'Sale INV-20261111-0003', 'sale', 479, 1, '2026-11-11 09:23:00');
INSERT INTO public.stock_movements VALUES (859, 19, 22, 1, 'sale', -1, 42, 'Sale INV-20261111-0004', 'sale', 480, 2, '2026-11-11 09:55:00');
INSERT INTO public.stock_movements VALUES (860, 2, 3, 1, 'sale', -3, 251, 'Sale INV-20261111-0004', 'sale', 480, 2, '2026-11-11 09:55:00');
INSERT INTO public.stock_movements VALUES (861, 3, 4, 1, 'sale', -1, 79, 'Sale INV-20261111-0005', 'sale', 481, 2, '2026-11-11 10:53:00');
INSERT INTO public.stock_movements VALUES (862, 5, 7, 1, 'sale', -1, 110, 'Sale INV-20261111-0005', 'sale', 481, 2, '2026-11-11 10:53:00');
INSERT INTO public.stock_movements VALUES (863, 9, 11, 1, 'sale', -4, 334, 'Sale INV-20261111-0005', 'sale', 481, 2, '2026-11-11 10:53:00');
INSERT INTO public.stock_movements VALUES (864, 4, 5, 1, 'sale', -2, 106, 'Sale INV-20261111-0006', 'sale', 482, 2, '2026-11-11 11:49:00');
INSERT INTO public.stock_movements VALUES (865, 14, 16, 1, 'sale', -2, 102, 'Sale INV-20261111-0006', 'sale', 482, 2, '2026-11-11 11:49:00');
INSERT INTO public.stock_movements VALUES (866, 11, 13, 1, 'sale', -3, 290, 'Sale INV-20261111-0007', 'sale', 483, 2, '2026-11-11 12:35:00');
INSERT INTO public.stock_movements VALUES (867, 10, 12, 1, 'sale', -2, 107, 'Sale INV-20261111-0008', 'sale', 484, 2, '2026-11-11 13:27:00');
INSERT INTO public.stock_movements VALUES (868, 18, 21, 1, 'sale', -1, 50, 'Sale INV-20261111-0009', 'sale', 485, 2, '2026-11-11 15:50:00');
INSERT INTO public.stock_movements VALUES (869, 1, 1, 1, 'sale', -7, 531, 'Sale INV-20261111-0009', 'sale', 485, 2, '2026-11-11 15:50:00');
INSERT INTO public.stock_movements VALUES (870, 5, 7, 1, 'sale', -2, 108, 'Sale INV-20261112-0001', 'sale', 486, 2, '2026-11-12 04:12:00');
INSERT INTO public.stock_movements VALUES (871, 9, 11, 1, 'sale', -4, 330, 'Sale INV-20261112-0002', 'sale', 487, 2, '2026-11-12 05:42:00');
INSERT INTO public.stock_movements VALUES (872, 6, 8, 1, 'sale', -1, 96, 'Sale INV-20261112-0003', 'sale', 488, 2, '2026-11-12 07:11:00');
INSERT INTO public.stock_movements VALUES (873, 18, 21, 1, 'sale', -1, 49, 'Sale INV-20261112-0003', 'sale', 488, 2, '2026-11-12 07:11:00');
INSERT INTO public.stock_movements VALUES (874, 1, 1, 1, 'sale', -7, 524, 'Sale INV-20261112-0004', 'sale', 489, 2, '2026-11-12 10:13:00');
INSERT INTO public.stock_movements VALUES (875, 11, 13, 1, 'sale', -3, 287, 'Sale INV-20261112-0004', 'sale', 489, 2, '2026-11-12 10:13:00');
INSERT INTO public.stock_movements VALUES (876, 14, 16, 1, 'sale', -1, 101, 'Sale INV-20261112-0005', 'sale', 490, 2, '2026-11-12 10:14:00');
INSERT INTO public.stock_movements VALUES (877, 10, 12, 1, 'sale', -2, 105, 'Sale INV-20261112-0005', 'sale', 490, 2, '2026-11-12 10:14:00');
INSERT INTO public.stock_movements VALUES (878, 7, 9, 1, 'sale', -2, 153, 'Sale INV-20261112-0006', 'sale', 491, 2, '2026-11-12 10:47:00');
INSERT INTO public.stock_movements VALUES (879, 17, 19, 1, 'sale', -1, 87, 'Sale INV-20261112-0006', 'sale', 491, 2, '2026-11-12 10:47:00');
INSERT INTO public.stock_movements VALUES (880, 3, 4, 1, 'sale', -1, 78, 'Sale INV-20261112-0007', 'sale', 492, 2, '2026-11-12 11:48:00');
INSERT INTO public.stock_movements VALUES (881, 2, 3, 1, 'sale', -3, 248, 'Sale INV-20261112-0008', 'sale', 493, 2, '2026-11-12 12:09:00');
INSERT INTO public.stock_movements VALUES (882, 12, 14, 1, 'sale', -1, 128, 'Sale INV-20261112-0008', 'sale', 493, 2, '2026-11-12 12:09:00');
INSERT INTO public.stock_movements VALUES (883, 4, 5, 1, 'sale', -1, 105, 'Sale INV-20261112-0008', 'sale', 493, 2, '2026-11-12 12:09:00');
INSERT INTO public.stock_movements VALUES (884, 12, 14, 1, 'sale', -1, 127, 'Sale INV-20261113-0001', 'sale', 494, 2, '2026-11-13 05:13:00');
INSERT INTO public.stock_movements VALUES (885, 2, 3, 1, 'sale', -3, 245, 'Sale INV-20261113-0001', 'sale', 494, 2, '2026-11-13 05:13:00');
INSERT INTO public.stock_movements VALUES (886, 9, 11, 1, 'sale', -4, 326, 'Sale INV-20261113-0001', 'sale', 494, 2, '2026-11-13 05:13:00');
INSERT INTO public.stock_movements VALUES (887, 10, 12, 1, 'sale', -2, 103, 'Sale INV-20261113-0002', 'sale', 495, 2, '2026-11-13 05:20:00');
INSERT INTO public.stock_movements VALUES (888, 7, 9, 1, 'sale', -2, 151, 'Sale INV-20261113-0002', 'sale', 495, 2, '2026-11-13 05:20:00');
INSERT INTO public.stock_movements VALUES (889, 3, 4, 1, 'sale', -1, 77, 'Sale INV-20261113-0002', 'sale', 495, 2, '2026-11-13 05:20:00');
INSERT INTO public.stock_movements VALUES (890, 17, 19, 1, 'sale', -1, 86, 'Sale INV-20261113-0003', 'sale', 496, 2, '2026-11-13 06:04:00');
INSERT INTO public.stock_movements VALUES (891, 18, 21, 1, 'sale', -1, 48, 'Sale INV-20261113-0003', 'sale', 496, 2, '2026-11-13 06:04:00');
INSERT INTO public.stock_movements VALUES (892, 11, 13, 1, 'sale', -3, 284, 'Sale INV-20261113-0003', 'sale', 496, 2, '2026-11-13 06:04:00');
INSERT INTO public.stock_movements VALUES (893, 5, 7, 1, 'sale', -1, 107, 'Sale INV-20261113-0004', 'sale', 497, 2, '2026-11-13 08:33:00');
INSERT INTO public.stock_movements VALUES (894, 4, 5, 1, 'sale', -2, 103, 'Sale INV-20261113-0004', 'sale', 497, 2, '2026-11-13 08:33:00');
INSERT INTO public.stock_movements VALUES (895, 14, 16, 1, 'sale', -1, 100, 'Sale INV-20261113-0005', 'sale', 498, 2, '2026-11-13 08:51:00');
INSERT INTO public.stock_movements VALUES (896, 1, 1, 1, 'sale', -7, 517, 'Sale INV-20261113-0006', 'sale', 499, 2, '2026-11-13 14:01:00');
INSERT INTO public.stock_movements VALUES (897, 6, 8, 1, 'sale', -1, 95, 'Sale INV-20261113-0007', 'sale', 500, 2, '2026-11-13 14:55:00');
INSERT INTO public.stock_movements VALUES (898, 11, 13, 1, 'sale', -2, 282, 'Sale INV-20261114-0001', 'sale', 501, 2, '2026-11-14 06:18:00');
INSERT INTO public.stock_movements VALUES (899, 7, 9, 1, 'sale', -2, 149, 'Sale INV-20261114-0001', 'sale', 501, 2, '2026-11-14 06:18:00');
INSERT INTO public.stock_movements VALUES (900, 1, 1, 1, 'sale', -6, 511, 'Sale INV-20261114-0001', 'sale', 501, 2, '2026-11-14 06:18:00');
INSERT INTO public.stock_movements VALUES (901, 4, 5, 1, 'sale', -1, 102, 'Sale INV-20261114-0002', 'sale', 502, 2, '2026-11-14 09:06:00');
INSERT INTO public.stock_movements VALUES (902, 5, 7, 1, 'sale', -1, 106, 'Sale INV-20261114-0002', 'sale', 502, 2, '2026-11-14 09:06:00');
INSERT INTO public.stock_movements VALUES (903, 14, 16, 1, 'sale', -1, 99, 'Sale INV-20261114-0002', 'sale', 502, 2, '2026-11-14 09:06:00');
INSERT INTO public.stock_movements VALUES (904, 17, 19, 1, 'sale', -1, 85, 'Sale INV-20261114-0003', 'sale', 503, 2, '2026-11-14 09:52:00');
INSERT INTO public.stock_movements VALUES (905, 3, 4, 1, 'sale', -1, 76, 'Sale INV-20261114-0004', 'sale', 504, 2, '2026-11-14 09:55:00');
INSERT INTO public.stock_movements VALUES (906, 9, 11, 1, 'sale', -4, 322, 'Sale INV-20261114-0004', 'sale', 504, 2, '2026-11-14 09:55:00');
INSERT INTO public.stock_movements VALUES (907, 18, 21, 1, 'sale', -1, 47, 'Sale INV-20261114-0005', 'sale', 505, 2, '2026-11-14 11:02:00');
INSERT INTO public.stock_movements VALUES (908, 13, 15, 1, 'sale', -1, 13, 'Sale INV-20261114-0005', 'sale', 505, 2, '2026-11-14 11:02:00');
INSERT INTO public.stock_movements VALUES (909, 19, 22, 1, 'sale', -1, 41, 'Sale INV-20261114-0006', 'sale', 506, 2, '2026-11-14 12:07:00');
INSERT INTO public.stock_movements VALUES (910, 6, 8, 1, 'sale', -1, 94, 'Sale INV-20261114-0006', 'sale', 506, 2, '2026-11-14 12:07:00');
INSERT INTO public.stock_movements VALUES (911, 2, 3, 1, 'sale', -2, 243, 'Sale INV-20261114-0007', 'sale', 507, 2, '2026-11-14 14:46:00');
INSERT INTO public.stock_movements VALUES (912, 12, 14, 1, 'sale', -1, 126, 'Sale INV-20261114-0007', 'sale', 507, 2, '2026-11-14 14:46:00');
INSERT INTO public.stock_movements VALUES (913, 10, 12, 1, 'sale', -2, 101, 'Sale INV-20261114-0007', 'sale', 507, 2, '2026-11-14 14:46:00');
INSERT INTO public.stock_movements VALUES (914, 17, 19, 1, 'sale', -1, 84, 'Sale INV-20261115-0001', 'sale', 508, 2, '2026-11-15 04:15:00');
INSERT INTO public.stock_movements VALUES (915, 10, 12, 1, 'sale', -1, 100, 'Sale INV-20261115-0002', 'sale', 509, 2, '2026-11-15 04:57:00');
INSERT INTO public.stock_movements VALUES (916, 11, 13, 1, 'sale', -3, 279, 'Sale INV-20261115-0003', 'sale', 510, 2, '2026-11-15 06:35:00');
INSERT INTO public.stock_movements VALUES (917, 14, 16, 1, 'sale', -1, 98, 'Sale INV-20261115-0004', 'sale', 511, 2, '2026-11-15 08:16:00');
INSERT INTO public.stock_movements VALUES (918, 2, 3, 1, 'sale', -2, 241, 'Sale INV-20261115-0005', 'sale', 512, 2, '2026-11-15 08:35:00');
INSERT INTO public.stock_movements VALUES (919, 1, 1, 1, 'sale', -5, 506, 'Sale INV-20261115-0005', 'sale', 512, 2, '2026-11-15 08:35:00');
INSERT INTO public.stock_movements VALUES (920, 4, 5, 1, 'sale', -1, 101, 'Sale INV-20261115-0006', 'sale', 513, 1, '2026-11-15 10:20:00');
INSERT INTO public.stock_movements VALUES (921, 7, 9, 1, 'sale', -1, 148, 'Sale INV-20261115-0006', 'sale', 513, 1, '2026-11-15 10:20:00');
INSERT INTO public.stock_movements VALUES (922, 5, 7, 1, 'sale', -1, 105, 'Sale INV-20261115-0006', 'sale', 513, 1, '2026-11-15 10:20:00');
INSERT INTO public.stock_movements VALUES (923, 12, 14, 1, 'sale', -2, 124, 'Sale INV-20261115-0007', 'sale', 514, 2, '2026-11-15 10:34:00');
INSERT INTO public.stock_movements VALUES (924, 3, 4, 1, 'sale', -1, 75, 'Sale INV-20261115-0008', 'sale', 515, 2, '2026-11-15 14:32:00');
INSERT INTO public.stock_movements VALUES (925, 6, 8, 1, 'sale', -1, 93, 'Sale INV-20261115-0008', 'sale', 515, 2, '2026-11-15 14:32:00');
INSERT INTO public.stock_movements VALUES (926, 9, 11, 1, 'sale', -3, 319, 'Sale INV-20261115-0008', 'sale', 515, 2, '2026-11-15 14:32:00');
INSERT INTO public.stock_movements VALUES (927, 9, 11, 1, 'sale', -4, 315, 'Sale INV-20261116-0001', 'sale', 516, 2, '2026-11-16 05:01:00');
INSERT INTO public.stock_movements VALUES (928, 4, 5, 1, 'sale', -1, 100, 'Sale INV-20261116-0002', 'sale', 517, 2, '2026-11-16 05:10:00');
INSERT INTO public.stock_movements VALUES (929, 18, 21, 1, 'sale', -1, 46, 'Sale INV-20261116-0003', 'sale', 518, 2, '2026-11-16 05:33:00');
INSERT INTO public.stock_movements VALUES (930, 17, 19, 1, 'sale', -1, 83, 'Sale INV-20261116-0003', 'sale', 518, 2, '2026-11-16 05:33:00');
INSERT INTO public.stock_movements VALUES (931, 11, 13, 1, 'sale', -3, 276, 'Sale INV-20261116-0003', 'sale', 518, 2, '2026-11-16 05:33:00');
INSERT INTO public.stock_movements VALUES (932, 3, 4, 1, 'sale', -2, 73, 'Sale INV-20261116-0004', 'sale', 519, 2, '2026-11-16 07:17:00');
INSERT INTO public.stock_movements VALUES (933, 1, 1, 1, 'sale', -7, 499, 'Sale INV-20261116-0004', 'sale', 519, 2, '2026-11-16 07:17:00');
INSERT INTO public.stock_movements VALUES (934, 6, 8, 1, 'sale', -1, 92, 'Sale INV-20261116-0004', 'sale', 519, 2, '2026-11-16 07:17:00');
INSERT INTO public.stock_movements VALUES (935, 2, 3, 1, 'sale', -3, 238, 'Sale INV-20261116-0005', 'sale', 520, 2, '2026-11-16 11:44:00');
INSERT INTO public.stock_movements VALUES (936, 7, 9, 1, 'sale', -2, 146, 'Sale INV-20261116-0005', 'sale', 520, 2, '2026-11-16 11:44:00');
INSERT INTO public.stock_movements VALUES (937, 19, 22, 1, 'sale', -1, 40, 'Sale INV-20261116-0006', 'sale', 521, 2, '2026-11-16 12:16:00');
INSERT INTO public.stock_movements VALUES (938, 5, 7, 1, 'sale', -1, 104, 'Sale INV-20261116-0007', 'sale', 522, 2, '2026-11-16 12:19:00');
INSERT INTO public.stock_movements VALUES (939, 12, 14, 1, 'sale', -1, 123, 'Sale INV-20261116-0008', 'sale', 523, 2, '2026-11-16 13:40:00');
INSERT INTO public.stock_movements VALUES (940, 14, 16, 1, 'sale', -2, 96, 'Sale INV-20261116-0009', 'sale', 524, 2, '2026-11-16 15:44:00');
INSERT INTO public.stock_movements VALUES (941, 10, 12, 1, 'sale', -2, 98, 'Sale INV-20261116-0009', 'sale', 524, 2, '2026-11-16 15:44:00');
INSERT INTO public.stock_movements VALUES (942, 16, 18, 1, 'sale', -1, 34, 'Sale INV-20261116-0009', 'sale', 524, 2, '2026-11-16 15:44:00');
INSERT INTO public.stock_movements VALUES (943, 5, 7, 1, 'sale', -1, 103, 'Sale INV-20261117-0001', 'sale', 525, 1, '2026-11-17 04:50:00');
INSERT INTO public.stock_movements VALUES (944, 7, 9, 1, 'sale', -2, 144, 'Sale INV-20261117-0001', 'sale', 525, 1, '2026-11-17 04:50:00');
INSERT INTO public.stock_movements VALUES (945, 10, 12, 1, 'sale', -4, 94, 'Sale INV-20261117-0002', 'sale', 526, 2, '2026-11-17 07:14:00');
INSERT INTO public.stock_movements VALUES (946, 9, 11, 1, 'sale', -4, 311, 'Sale INV-20261117-0002', 'sale', 526, 2, '2026-11-17 07:14:00');
INSERT INTO public.stock_movements VALUES (947, 2, 3, 1, 'sale', -3, 235, 'Sale INV-20261117-0002', 'sale', 526, 2, '2026-11-17 07:14:00');
INSERT INTO public.stock_movements VALUES (948, 12, 14, 1, 'sale', -1, 122, 'Sale INV-20261117-0003', 'sale', 527, 2, '2026-11-17 07:41:00');
INSERT INTO public.stock_movements VALUES (949, 17, 19, 1, 'sale', -1, 82, 'Sale INV-20261117-0004', 'sale', 528, 2, '2026-11-17 10:00:00');
INSERT INTO public.stock_movements VALUES (950, 1, 1, 1, 'sale', -7, 492, 'Sale INV-20261117-0004', 'sale', 528, 2, '2026-11-17 10:00:00');
INSERT INTO public.stock_movements VALUES (951, 11, 13, 1, 'sale', -5, 271, 'Sale INV-20261117-0005', 'sale', 529, 2, '2026-11-17 10:09:00');
INSERT INTO public.stock_movements VALUES (952, 3, 4, 1, 'sale', -1, 72, 'Sale INV-20261117-0006', 'sale', 530, 2, '2026-11-17 13:23:00');
INSERT INTO public.stock_movements VALUES (953, 4, 5, 1, 'sale', -1, 99, 'Sale INV-20261117-0007', 'sale', 531, 2, '2026-11-17 13:31:00');
INSERT INTO public.stock_movements VALUES (954, 6, 8, 1, 'sale', -1, 91, 'Sale INV-20261117-0008', 'sale', 532, 2, '2026-11-17 14:31:00');
INSERT INTO public.stock_movements VALUES (955, 14, 16, 1, 'sale', -1, 95, 'Sale INV-20261117-0009', 'sale', 533, 2, '2026-11-17 15:11:00');
INSERT INTO public.stock_movements VALUES (956, 18, 21, 1, 'sale', -1, 45, 'Sale INV-20261117-0010', 'sale', 534, 2, '2026-11-17 15:30:00');
INSERT INTO public.stock_movements VALUES (957, 16, 18, 1, 'sale', -1, 33, 'Sale INV-20261117-0010', 'sale', 534, 2, '2026-11-17 15:30:00');
INSERT INTO public.stock_movements VALUES (958, 7, 9, 1, 'sale', -2, 142, 'Sale INV-20261118-0001', 'sale', 535, 2, '2026-11-18 04:57:00');
INSERT INTO public.stock_movements VALUES (959, 3, 4, 1, 'sale', -1, 71, 'Sale INV-20261118-0002', 'sale', 536, 2, '2026-11-18 05:19:00');
INSERT INTO public.stock_movements VALUES (960, 17, 19, 1, 'sale', -1, 81, 'Sale INV-20261118-0003', 'sale', 537, 2, '2026-11-18 06:03:00');
INSERT INTO public.stock_movements VALUES (961, 6, 8, 1, 'sale', -1, 90, 'Sale INV-20261118-0003', 'sale', 537, 2, '2026-11-18 06:03:00');
INSERT INTO public.stock_movements VALUES (962, 12, 14, 1, 'sale', -1, 121, 'Sale INV-20261118-0003', 'sale', 537, 2, '2026-11-18 06:03:00');
INSERT INTO public.stock_movements VALUES (963, 2, 3, 1, 'sale', -3, 232, 'Sale INV-20261118-0004', 'sale', 538, 2, '2026-11-18 08:22:00');
INSERT INTO public.stock_movements VALUES (964, 11, 13, 1, 'sale', -5, 266, 'Sale INV-20261118-0005', 'sale', 539, 2, '2026-11-18 10:04:00');
INSERT INTO public.stock_movements VALUES (965, 14, 16, 1, 'sale', -1, 94, 'Sale INV-20261118-0005', 'sale', 539, 2, '2026-11-18 10:04:00');
INSERT INTO public.stock_movements VALUES (966, 9, 11, 1, 'sale', -4, 307, 'Sale INV-20261118-0005', 'sale', 539, 2, '2026-11-18 10:04:00');
INSERT INTO public.stock_movements VALUES (967, 18, 21, 1, 'sale', -1, 44, 'Sale INV-20261118-0006', 'sale', 540, 2, '2026-11-18 13:12:00');
INSERT INTO public.stock_movements VALUES (968, 1, 1, 1, 'sale', -7, 485, 'Sale INV-20261118-0006', 'sale', 540, 2, '2026-11-18 13:12:00');
INSERT INTO public.stock_movements VALUES (969, 10, 12, 1, 'sale', -3, 91, 'Sale INV-20261118-0007', 'sale', 541, 2, '2026-11-18 14:09:00');
INSERT INTO public.stock_movements VALUES (970, 4, 5, 1, 'sale', -1, 98, 'Sale INV-20261118-0008', 'sale', 542, 2, '2026-11-18 14:49:00');
INSERT INTO public.stock_movements VALUES (971, 5, 7, 1, 'sale', -1, 102, 'Sale INV-20261118-0009', 'sale', 543, 2, '2026-11-18 15:29:00');
INSERT INTO public.stock_movements VALUES (972, 3, 4, 1, 'sale', -1, 70, 'Sale INV-20261119-0001', 'sale', 544, 2, '2026-11-19 06:39:00');
INSERT INTO public.stock_movements VALUES (973, 1, 1, 1, 'sale', -7, 478, 'Sale INV-20261119-0001', 'sale', 544, 2, '2026-11-19 06:39:00');
INSERT INTO public.stock_movements VALUES (974, 7, 9, 1, 'sale', -2, 140, 'Sale INV-20261119-0002', 'sale', 545, 2, '2026-11-19 09:12:00');
INSERT INTO public.stock_movements VALUES (975, 18, 21, 1, 'sale', -1, 43, 'Sale INV-20261119-0003', 'sale', 546, 2, '2026-11-19 13:10:00');
INSERT INTO public.stock_movements VALUES (976, 12, 14, 1, 'sale', -2, 119, 'Sale INV-20261119-0004', 'sale', 547, 2, '2026-11-19 14:35:00');
INSERT INTO public.stock_movements VALUES (977, 10, 12, 1, 'sale', -3, 88, 'Sale INV-20261119-0005', 'sale', 548, 2, '2026-11-19 14:37:00');
INSERT INTO public.stock_movements VALUES (978, 4, 5, 1, 'sale', -1, 97, 'Sale INV-20261119-0005', 'sale', 548, 2, '2026-11-19 14:37:00');
INSERT INTO public.stock_movements VALUES (979, 11, 13, 1, 'sale', -5, 261, 'Sale INV-20261119-0005', 'sale', 548, 2, '2026-11-19 14:37:00');
INSERT INTO public.stock_movements VALUES (980, 5, 7, 1, 'sale', -2, 100, 'Sale INV-20261119-0006', 'sale', 549, 2, '2026-11-19 14:38:00');
INSERT INTO public.stock_movements VALUES (981, 6, 8, 1, 'sale', -1, 89, 'Sale INV-20261119-0006', 'sale', 549, 2, '2026-11-19 14:38:00');
INSERT INTO public.stock_movements VALUES (982, 9, 11, 1, 'sale', -4, 303, 'Sale INV-20261119-0006', 'sale', 549, 2, '2026-11-19 14:38:00');
INSERT INTO public.stock_movements VALUES (983, 2, 3, 1, 'sale', -3, 229, 'Sale INV-20261119-0007', 'sale', 550, 2, '2026-11-19 15:27:00');
INSERT INTO public.stock_movements VALUES (984, 17, 19, 1, 'sale', -1, 80, 'Sale INV-20261119-0008', 'sale', 551, 1, '2026-11-19 15:50:00');
INSERT INTO public.stock_movements VALUES (985, 14, 16, 1, 'sale', -1, 93, 'Sale INV-20261119-0008', 'sale', 551, 1, '2026-11-19 15:50:00');
INSERT INTO public.stock_movements VALUES (986, 6, 8, 1, 'sale', -1, 88, 'Sale INV-20261120-0001', 'sale', 552, 2, '2026-11-20 05:03:00');
INSERT INTO public.stock_movements VALUES (987, 2, 3, 1, 'sale', -3, 226, 'Sale INV-20261120-0001', 'sale', 552, 2, '2026-11-20 05:03:00');
INSERT INTO public.stock_movements VALUES (988, 17, 19, 1, 'sale', -1, 79, 'Sale INV-20261120-0002', 'sale', 553, 2, '2026-11-20 05:29:00');
INSERT INTO public.stock_movements VALUES (989, 19, 22, 1, 'sale', -1, 39, 'Sale INV-20261120-0003', 'sale', 554, 2, '2026-11-20 06:21:00');
INSERT INTO public.stock_movements VALUES (990, 1, 1, 1, 'sale', -7, 471, 'Sale INV-20261120-0004', 'sale', 555, 2, '2026-11-20 09:41:00');
INSERT INTO public.stock_movements VALUES (991, 9, 11, 1, 'sale', -4, 299, 'Sale INV-20261120-0004', 'sale', 555, 2, '2026-11-20 09:41:00');
INSERT INTO public.stock_movements VALUES (992, 5, 7, 1, 'sale', -2, 98, 'Sale INV-20261120-0005', 'sale', 556, 2, '2026-11-20 10:03:00');
INSERT INTO public.stock_movements VALUES (993, 14, 16, 1, 'sale', -1, 92, 'Sale INV-20261120-0005', 'sale', 556, 2, '2026-11-20 10:03:00');
INSERT INTO public.stock_movements VALUES (994, 4, 5, 1, 'sale', -2, 95, 'Sale INV-20261120-0006', 'sale', 557, 2, '2026-11-20 11:07:00');
INSERT INTO public.stock_movements VALUES (995, 7, 9, 1, 'sale', -2, 138, 'Sale INV-20261120-0007', 'sale', 558, 2, '2026-11-20 11:39:00');
INSERT INTO public.stock_movements VALUES (996, 12, 14, 1, 'sale', -2, 117, 'Sale INV-20261120-0007', 'sale', 558, 2, '2026-11-20 11:39:00');
INSERT INTO public.stock_movements VALUES (997, 10, 12, 1, 'sale', -3, 85, 'Sale INV-20261120-0008', 'sale', 559, 2, '2026-11-20 13:28:00');
INSERT INTO public.stock_movements VALUES (998, 11, 13, 1, 'sale', -4, 257, 'Sale INV-20261120-0009', 'sale', 560, 2, '2026-11-20 13:34:00');
INSERT INTO public.stock_movements VALUES (999, 3, 4, 1, 'sale', -1, 69, 'Sale INV-20261120-0009', 'sale', 560, 2, '2026-11-20 13:34:00');
INSERT INTO public.stock_movements VALUES (1000, 18, 21, 1, 'sale', -1, 42, 'Sale INV-20261120-0009', 'sale', 560, 2, '2026-11-20 13:34:00');
INSERT INTO public.stock_movements VALUES (1001, 9, 11, 1, 'sale', -3, 296, 'Sale INV-20261121-0001', 'sale', 561, 2, '2026-11-21 05:07:00');
INSERT INTO public.stock_movements VALUES (1002, 6, 8, 1, 'sale', -1, 87, 'Sale INV-20261121-0002', 'sale', 562, 2, '2026-11-21 07:56:00');
INSERT INTO public.stock_movements VALUES (1003, 7, 9, 1, 'sale', -2, 136, 'Sale INV-20261121-0003', 'sale', 563, 2, '2026-11-21 08:36:00');
INSERT INTO public.stock_movements VALUES (1004, 3, 4, 1, 'sale', -1, 68, 'Sale INV-20261121-0004', 'sale', 564, 2, '2026-11-21 09:20:00');
INSERT INTO public.stock_movements VALUES (1005, 5, 7, 1, 'sale', -1, 97, 'Sale INV-20261121-0004', 'sale', 564, 2, '2026-11-21 09:20:00');
INSERT INTO public.stock_movements VALUES (1006, 12, 14, 1, 'sale', -1, 116, 'Sale INV-20261121-0004', 'sale', 564, 2, '2026-11-21 09:20:00');
INSERT INTO public.stock_movements VALUES (1007, 2, 3, 1, 'sale', -2, 224, 'Sale INV-20261121-0005', 'sale', 565, 1, '2026-11-21 11:48:00');
INSERT INTO public.stock_movements VALUES (1008, 4, 5, 1, 'sale', -1, 94, 'Sale INV-20261121-0005', 'sale', 565, 1, '2026-11-21 11:48:00');
INSERT INTO public.stock_movements VALUES (1009, 10, 12, 1, 'sale', -2, 83, 'Sale INV-20261121-0006', 'sale', 566, 1, '2026-11-21 12:23:00');
INSERT INTO public.stock_movements VALUES (1010, 11, 13, 1, 'sale', -4, 253, 'Sale INV-20261121-0006', 'sale', 566, 1, '2026-11-21 12:23:00');
INSERT INTO public.stock_movements VALUES (1011, 1, 1, 1, 'sale', -6, 465, 'Sale INV-20261121-0006', 'sale', 566, 1, '2026-11-21 12:23:00');
INSERT INTO public.stock_movements VALUES (1012, 16, 18, 1, 'sale', -1, 32, 'Sale INV-20261121-0007', 'sale', 567, 2, '2026-11-21 12:34:00');
INSERT INTO public.stock_movements VALUES (1013, 14, 16, 1, 'sale', -1, 91, 'Sale INV-20261121-0008', 'sale', 568, 1, '2026-11-21 12:53:00');
INSERT INTO public.stock_movements VALUES (1014, 7, 9, 1, 'sale', -1, 135, 'Sale INV-20261122-0001', 'sale', 569, 2, '2026-11-22 06:06:00');
INSERT INTO public.stock_movements VALUES (1015, 10, 12, 1, 'sale', -3, 80, 'Sale INV-20261122-0002', 'sale', 570, 2, '2026-11-22 07:03:00');
INSERT INTO public.stock_movements VALUES (1016, 2, 3, 1, 'sale', -2, 222, 'Sale INV-20261122-0003', 'sale', 571, 2, '2026-11-22 08:55:00');
INSERT INTO public.stock_movements VALUES (1017, 17, 19, 1, 'sale', -1, 78, 'Sale INV-20261122-0003', 'sale', 571, 2, '2026-11-22 08:55:00');
INSERT INTO public.stock_movements VALUES (1018, 12, 14, 1, 'sale', -1, 115, 'Sale INV-20261122-0003', 'sale', 571, 2, '2026-11-22 08:55:00');
INSERT INTO public.stock_movements VALUES (1019, 11, 13, 1, 'sale', -4, 249, 'Sale INV-20261122-0004', 'sale', 572, 2, '2026-11-22 09:43:00');
INSERT INTO public.stock_movements VALUES (1020, 1, 1, 1, 'sale', -5, 460, 'Sale INV-20261122-0005', 'sale', 573, 2, '2026-11-22 11:41:00');
INSERT INTO public.stock_movements VALUES (1021, 18, 21, 1, 'sale', -1, 41, 'Sale INV-20261122-0005', 'sale', 573, 2, '2026-11-22 11:41:00');
INSERT INTO public.stock_movements VALUES (1022, 4, 5, 1, 'sale', -1, 93, 'Sale INV-20261122-0006', 'sale', 574, 2, '2026-11-22 11:45:00');
INSERT INTO public.stock_movements VALUES (1023, 6, 8, 1, 'sale', -1, 86, 'Sale INV-20261122-0007', 'sale', 575, 2, '2026-11-22 12:43:00');
INSERT INTO public.stock_movements VALUES (1024, 5, 7, 1, 'sale', -1, 96, 'Sale INV-20261122-0007', 'sale', 575, 2, '2026-11-22 12:43:00');
INSERT INTO public.stock_movements VALUES (1025, 14, 16, 1, 'sale', -1, 90, 'Sale INV-20261122-0007', 'sale', 575, 2, '2026-11-22 12:43:00');
INSERT INTO public.stock_movements VALUES (1026, 3, 4, 1, 'sale', -1, 67, 'Sale INV-20261122-0008', 'sale', 576, 2, '2026-11-22 14:22:00');
INSERT INTO public.stock_movements VALUES (1027, 9, 11, 1, 'sale', -4, 292, 'Sale INV-20261122-0009', 'sale', 577, 2, '2026-11-22 14:37:00');
INSERT INTO public.stock_movements VALUES (1028, 16, 18, 1, 'sale', -1, 31, 'Sale INV-20261123-0001', 'sale', 578, 2, '2026-11-23 05:35:00');
INSERT INTO public.stock_movements VALUES (1029, 12, 14, 1, 'sale', -2, 113, 'Sale INV-20261123-0002', 'sale', 579, 1, '2026-11-23 05:51:00');
INSERT INTO public.stock_movements VALUES (1030, 1, 1, 1, 'sale', -7, 453, 'Sale INV-20261123-0003', 'sale', 580, 2, '2026-11-23 06:01:00');
INSERT INTO public.stock_movements VALUES (1031, 5, 7, 1, 'sale', -1, 95, 'Sale INV-20261123-0004', 'sale', 581, 2, '2026-11-23 06:12:00');
INSERT INTO public.stock_movements VALUES (1032, 11, 13, 1, 'sale', -5, 244, 'Sale INV-20261123-0004', 'sale', 581, 2, '2026-11-23 06:12:00');
INSERT INTO public.stock_movements VALUES (1033, 3, 4, 1, 'sale', -1, 66, 'Sale INV-20261123-0005', 'sale', 582, 2, '2026-11-23 07:04:00');
INSERT INTO public.stock_movements VALUES (1034, 7, 9, 1, 'sale', -2, 133, 'Sale INV-20261123-0005', 'sale', 582, 2, '2026-11-23 07:04:00');
INSERT INTO public.stock_movements VALUES (1035, 17, 19, 1, 'sale', -1, 77, 'Sale INV-20261123-0005', 'sale', 582, 2, '2026-11-23 07:04:00');
INSERT INTO public.stock_movements VALUES (1036, 4, 5, 1, 'sale', -2, 91, 'Sale INV-20261123-0006', 'sale', 583, 2, '2026-11-23 09:37:00');
INSERT INTO public.stock_movements VALUES (1037, 14, 16, 1, 'sale', -2, 88, 'Sale INV-20261123-0006', 'sale', 583, 2, '2026-11-23 09:37:00');
INSERT INTO public.stock_movements VALUES (1038, 10, 12, 1, 'sale', -3, 77, 'Sale INV-20261123-0007', 'sale', 584, 2, '2026-11-23 11:17:00');
INSERT INTO public.stock_movements VALUES (1039, 6, 8, 1, 'sale', -1, 85, 'Sale INV-20261123-0008', 'sale', 585, 2, '2026-11-23 11:17:00');
INSERT INTO public.stock_movements VALUES (1040, 9, 11, 1, 'sale', -4, 288, 'Sale INV-20261123-0008', 'sale', 585, 2, '2026-11-23 11:17:00');
INSERT INTO public.stock_movements VALUES (1041, 2, 3, 1, 'sale', -3, 219, 'Sale INV-20261123-0009', 'sale', 586, 2, '2026-11-23 14:30:00');
INSERT INTO public.stock_movements VALUES (1042, 2, 3, 1, 'sale', -3, 216, 'Sale INV-20261124-0001', 'sale', 587, 2, '2026-11-24 05:07:00');
INSERT INTO public.stock_movements VALUES (1043, 10, 12, 1, 'sale', -3, 74, 'Sale INV-20261124-0001', 'sale', 587, 2, '2026-11-24 05:07:00');
INSERT INTO public.stock_movements VALUES (1044, 1, 1, 1, 'sale', -7, 446, 'Sale INV-20261124-0002', 'sale', 588, 2, '2026-11-24 05:34:00');
INSERT INTO public.stock_movements VALUES (1045, 9, 11, 1, 'sale', -4, 284, 'Sale INV-20261124-0003', 'sale', 589, 2, '2026-11-24 06:26:00');
INSERT INTO public.stock_movements VALUES (1046, 12, 14, 1, 'sale', -2, 111, 'Sale INV-20261124-0003', 'sale', 589, 2, '2026-11-24 06:26:00');
INSERT INTO public.stock_movements VALUES (1047, 17, 19, 1, 'sale', -1, 76, 'Sale INV-20261124-0004', 'sale', 590, 2, '2026-11-24 07:14:00');
INSERT INTO public.stock_movements VALUES (1048, 7, 9, 1, 'sale', -2, 131, 'Sale INV-20261124-0005', 'sale', 591, 2, '2026-11-24 07:33:00');
INSERT INTO public.stock_movements VALUES (1049, 11, 13, 1, 'sale', -5, 239, 'Sale INV-20261124-0006', 'sale', 592, 2, '2026-11-24 09:15:00');
INSERT INTO public.stock_movements VALUES (1050, 14, 16, 1, 'sale', -1, 87, 'Sale INV-20261124-0007', 'sale', 593, 2, '2026-11-24 12:28:00');
INSERT INTO public.stock_movements VALUES (1051, 18, 21, 1, 'sale', -1, 40, 'Sale INV-20261124-0008', 'sale', 594, 2, '2026-11-24 12:53:00');
INSERT INTO public.stock_movements VALUES (1052, 3, 4, 1, 'sale', -1, 65, 'Sale INV-20261124-0009', 'sale', 595, 1, '2026-11-24 12:57:00');
INSERT INTO public.stock_movements VALUES (1053, 5, 7, 1, 'sale', -1, 94, 'Sale INV-20261124-0010', 'sale', 596, 2, '2026-11-24 14:41:00');
INSERT INTO public.stock_movements VALUES (1054, 4, 5, 1, 'sale', -1, 90, 'Sale INV-20261124-0010', 'sale', 596, 2, '2026-11-24 14:41:00');
INSERT INTO public.stock_movements VALUES (1055, 6, 8, 1, 'sale', -1, 84, 'Sale INV-20261124-0010', 'sale', 596, 2, '2026-11-24 14:41:00');
INSERT INTO public.stock_movements VALUES (1056, 9, 11, 1, 'sale', -4, 280, 'Sale INV-20261125-0001', 'sale', 597, 1, '2026-11-25 04:51:00');
INSERT INTO public.stock_movements VALUES (1057, 3, 4, 1, 'sale', -1, 64, 'Sale INV-20261125-0001', 'sale', 597, 1, '2026-11-25 04:51:00');
INSERT INTO public.stock_movements VALUES (1058, 18, 21, 1, 'sale', -1, 39, 'Sale INV-20261125-0001', 'sale', 597, 1, '2026-11-25 04:51:00');
INSERT INTO public.stock_movements VALUES (1059, 11, 13, 1, 'sale', -5, 234, 'Sale INV-20261125-0002', 'sale', 598, 2, '2026-11-25 04:55:00');
INSERT INTO public.stock_movements VALUES (1060, 14, 16, 1, 'sale', -2, 85, 'Sale INV-20261125-0002', 'sale', 598, 2, '2026-11-25 04:55:00');
INSERT INTO public.stock_movements VALUES (1061, 6, 8, 1, 'sale', -1, 83, 'Sale INV-20261125-0002', 'sale', 598, 2, '2026-11-25 04:55:00');
INSERT INTO public.stock_movements VALUES (1062, 2, 3, 1, 'sale', -3, 213, 'Sale INV-20261125-0003', 'sale', 599, 2, '2026-11-25 06:32:00');
INSERT INTO public.stock_movements VALUES (1063, 1, 1, 1, 'sale', -7, 439, 'Sale INV-20261125-0003', 'sale', 599, 2, '2026-11-25 06:32:00');
INSERT INTO public.stock_movements VALUES (1064, 17, 19, 1, 'sale', -1, 75, 'Sale INV-20261125-0004', 'sale', 600, 2, '2026-11-25 07:31:00');
INSERT INTO public.stock_movements VALUES (1065, 10, 12, 1, 'sale', -3, 71, 'Sale INV-20261125-0005', 'sale', 601, 2, '2026-11-25 13:47:00');
INSERT INTO public.stock_movements VALUES (1066, 7, 9, 1, 'sale', -2, 129, 'Sale INV-20261125-0005', 'sale', 601, 2, '2026-11-25 13:47:00');
INSERT INTO public.stock_movements VALUES (1067, 4, 5, 1, 'sale', -2, 88, 'Sale INV-20261125-0006', 'sale', 602, 2, '2026-11-25 14:31:00');
INSERT INTO public.stock_movements VALUES (1068, 12, 14, 1, 'sale', -2, 109, 'Sale INV-20261125-0006', 'sale', 602, 2, '2026-11-25 14:31:00');
INSERT INTO public.stock_movements VALUES (1069, 5, 7, 1, 'sale', -1, 93, 'Sale INV-20261125-0006', 'sale', 602, 2, '2026-11-25 14:31:00');
INSERT INTO public.stock_movements VALUES (1070, 10, 12, 1, 'sale', -3, 68, 'Sale INV-20261126-0001', 'sale', 603, 2, '2026-11-26 09:09:00');
INSERT INTO public.stock_movements VALUES (1071, 3, 4, 1, 'sale', -1, 63, 'Sale INV-20261126-0002', 'sale', 604, 2, '2026-11-26 09:35:00');
INSERT INTO public.stock_movements VALUES (1072, 7, 9, 1, 'sale', -2, 127, 'Sale INV-20261126-0002', 'sale', 604, 2, '2026-11-26 09:35:00');
INSERT INTO public.stock_movements VALUES (1073, 6, 8, 1, 'sale', -1, 82, 'Sale INV-20261126-0002', 'sale', 604, 2, '2026-11-26 09:35:00');
INSERT INTO public.stock_movements VALUES (1074, 4, 5, 1, 'sale', -1, 87, 'Sale INV-20261126-0003', 'sale', 605, 2, '2026-11-26 11:25:00');
INSERT INTO public.stock_movements VALUES (1075, 9, 11, 1, 'sale', -4, 276, 'Sale INV-20261126-0003', 'sale', 605, 2, '2026-11-26 11:25:00');
INSERT INTO public.stock_movements VALUES (1076, 11, 13, 1, 'sale', -5, 229, 'Sale INV-20261126-0003', 'sale', 605, 2, '2026-11-26 11:25:00');
INSERT INTO public.stock_movements VALUES (1077, 12, 14, 1, 'sale', -1, 108, 'Sale INV-20261126-0004', 'sale', 606, 2, '2026-11-26 11:35:00');
INSERT INTO public.stock_movements VALUES (1078, 14, 16, 1, 'sale', -1, 84, 'Sale INV-20261126-0005', 'sale', 607, 2, '2026-11-26 11:52:00');
INSERT INTO public.stock_movements VALUES (1079, 2, 3, 1, 'sale', -3, 210, 'Sale INV-20261126-0005', 'sale', 607, 2, '2026-11-26 11:52:00');
INSERT INTO public.stock_movements VALUES (1080, 5, 7, 1, 'sale', -1, 92, 'Sale INV-20261126-0005', 'sale', 607, 2, '2026-11-26 11:52:00');
INSERT INTO public.stock_movements VALUES (1081, 16, 18, 1, 'sale', -1, 30, 'Sale INV-20261126-0006', 'sale', 608, 2, '2026-11-26 12:40:00');
INSERT INTO public.stock_movements VALUES (1082, 1, 1, 1, 'sale', -7, 432, 'Sale INV-20261126-0007', 'sale', 609, 2, '2026-11-26 13:21:00');
INSERT INTO public.stock_movements VALUES (1083, 17, 19, 1, 'sale', -1, 74, 'Sale INV-20261126-0008', 'sale', 610, 2, '2026-11-26 13:47:00');
INSERT INTO public.stock_movements VALUES (1084, 1, 1, 1, 'sale', -7, 425, 'Sale INV-20261127-0001', 'sale', 611, 2, '2026-11-27 05:26:00');
INSERT INTO public.stock_movements VALUES (1086, 7, 9, 1, 'sale', -2, 125, 'Sale INV-20261127-0002', 'sale', 612, 2, '2026-11-27 06:27:00');
INSERT INTO public.stock_movements VALUES (1087, 12, 14, 1, 'sale', -2, 106, 'Sale INV-20261127-0003', 'sale', 613, 2, '2026-11-27 07:12:00');
INSERT INTO public.stock_movements VALUES (1088, 4, 5, 1, 'sale', -1, 86, 'Sale INV-20261127-0004', 'sale', 614, 2, '2026-11-27 08:00:00');
INSERT INTO public.stock_movements VALUES (1089, 9, 11, 1, 'sale', -4, 272, 'Sale INV-20261127-0005', 'sale', 615, 1, '2026-11-27 08:55:00');
INSERT INTO public.stock_movements VALUES (1090, 14, 16, 1, 'sale', -1, 83, 'Sale INV-20261127-0006', 'sale', 616, 2, '2026-11-27 10:03:00');
INSERT INTO public.stock_movements VALUES (1091, 17, 19, 1, 'sale', -1, 73, 'Sale INV-20261127-0007', 'sale', 617, 2, '2026-11-27 10:55:00');
INSERT INTO public.stock_movements VALUES (1092, 10, 12, 1, 'sale', -3, 65, 'Sale INV-20261127-0007', 'sale', 617, 2, '2026-11-27 10:55:00');
INSERT INTO public.stock_movements VALUES (1093, 3, 4, 1, 'sale', -1, 62, 'Sale INV-20261127-0007', 'sale', 617, 2, '2026-11-27 10:55:00');
INSERT INTO public.stock_movements VALUES (1094, 11, 13, 1, 'sale', -5, 224, 'Sale INV-20261127-0008', 'sale', 618, 2, '2026-11-27 14:38:00');
INSERT INTO public.stock_movements VALUES (1095, 2, 3, 1, 'sale', -3, 203, 'Sale INV-20261127-0008', 'sale', 618, 2, '2026-11-27 14:38:00');
INSERT INTO public.stock_movements VALUES (1096, 6, 8, 1, 'sale', -1, 81, 'Sale INV-20261127-0008', 'sale', 618, 2, '2026-11-27 14:38:00');
INSERT INTO public.stock_movements VALUES (1097, 5, 7, 1, 'sale', -1, 91, 'Sale INV-20261127-0009', 'sale', 619, 2, '2026-11-27 16:00:00');
INSERT INTO public.stock_movements VALUES (1098, 11, 13, 1, 'sale', -4, 220, 'Sale INV-20261128-0001', 'sale', 620, 2, '2026-11-28 05:24:00');
INSERT INTO public.stock_movements VALUES (1099, 12, 14, 1, 'sale', -1, 105, 'Sale INV-20261128-0001', 'sale', 620, 2, '2026-11-28 05:24:00');
INSERT INTO public.stock_movements VALUES (1100, 2, 3, 1, 'sale', -3, 200, 'Sale INV-20261128-0001', 'sale', 620, 2, '2026-11-28 05:24:00');
INSERT INTO public.stock_movements VALUES (1101, 6, 8, 1, 'sale', -1, 80, 'Sale INV-20261128-0002', 'sale', 621, 2, '2026-11-28 11:11:00');
INSERT INTO public.stock_movements VALUES (1102, 3, 4, 1, 'sale', -1, 61, 'Sale INV-20261128-0002', 'sale', 621, 2, '2026-11-28 11:11:00');
INSERT INTO public.stock_movements VALUES (1103, 7, 9, 1, 'sale', -1, 124, 'Sale INV-20261128-0003', 'sale', 622, 2, '2026-11-28 13:07:00');
INSERT INTO public.stock_movements VALUES (1104, 5, 7, 1, 'sale', -1, 90, 'Sale INV-20261128-0003', 'sale', 622, 2, '2026-11-28 13:07:00');
INSERT INTO public.stock_movements VALUES (1105, 1, 1, 1, 'sale', -5, 420, 'Sale INV-20261128-0004', 'sale', 623, 2, '2026-11-28 13:37:00');
INSERT INTO public.stock_movements VALUES (1106, 4, 5, 1, 'sale', -1, 85, 'Sale INV-20261128-0004', 'sale', 623, 2, '2026-11-28 13:37:00');
INSERT INTO public.stock_movements VALUES (1107, 9, 11, 1, 'sale', -3, 269, 'Sale INV-20261128-0005', 'sale', 624, 2, '2026-11-28 14:05:00');
INSERT INTO public.stock_movements VALUES (1108, 10, 12, 1, 'sale', -2, 63, 'Sale INV-20261128-0006', 'sale', 625, 2, '2026-11-28 14:30:00');
INSERT INTO public.stock_movements VALUES (1109, 14, 16, 1, 'sale', -1, 82, 'Sale INV-20261128-0007', 'sale', 626, 1, '2026-11-28 15:12:00');
INSERT INTO public.stock_movements VALUES (1110, 3, 4, 1, 'sale', -1, 60, 'Sale INV-20261129-0001', 'sale', 627, 2, '2026-11-29 04:12:00');
INSERT INTO public.stock_movements VALUES (1111, 7, 9, 1, 'sale', -2, 122, 'Sale INV-20261129-0001', 'sale', 627, 2, '2026-11-29 04:12:00');
INSERT INTO public.stock_movements VALUES (1112, 11, 13, 1, 'sale', -4, 216, 'Sale INV-20261129-0001', 'sale', 627, 2, '2026-11-29 04:12:00');
INSERT INTO public.stock_movements VALUES (1113, 17, 19, 1, 'sale', -1, 72, 'Sale INV-20261129-0002', 'sale', 628, 2, '2026-11-29 04:24:00');
INSERT INTO public.stock_movements VALUES (1114, 16, 18, 1, 'sale', -1, 29, 'Sale INV-20261129-0003', 'sale', 629, 2, '2026-11-29 05:39:00');
INSERT INTO public.stock_movements VALUES (1115, 4, 5, 1, 'sale', -1, 84, 'Sale INV-20261129-0004', 'sale', 630, 2, '2026-11-29 09:43:00');
INSERT INTO public.stock_movements VALUES (1116, 10, 12, 1, 'sale', -2, 61, 'Sale INV-20261129-0004', 'sale', 630, 2, '2026-11-29 09:43:00');
INSERT INTO public.stock_movements VALUES (1117, 9, 11, 1, 'sale', -4, 265, 'Sale INV-20261129-0005', 'sale', 631, 2, '2026-11-29 10:28:00');
INSERT INTO public.stock_movements VALUES (1118, 19, 22, 1, 'sale', -1, 38, 'Sale INV-20261129-0006', 'sale', 632, 2, '2026-11-29 11:52:00');
INSERT INTO public.stock_movements VALUES (1119, 2, 3, 1, 'sale', -2, 198, 'Sale INV-20261129-0006', 'sale', 632, 2, '2026-11-29 11:52:00');
INSERT INTO public.stock_movements VALUES (1120, 5, 7, 1, 'sale', -1, 89, 'Sale INV-20261129-0006', 'sale', 632, 2, '2026-11-29 11:52:00');
INSERT INTO public.stock_movements VALUES (1121, 12, 14, 1, 'sale', -1, 104, 'Sale INV-20261129-0007', 'sale', 633, 2, '2026-11-29 12:52:00');
INSERT INTO public.stock_movements VALUES (1122, 14, 16, 1, 'sale', -1, 81, 'Sale INV-20261129-0008', 'sale', 634, 1, '2026-11-29 14:13:00');
INSERT INTO public.stock_movements VALUES (1123, 1, 1, 1, 'sale', -6, 414, 'Sale INV-20261129-0009', 'sale', 635, 1, '2026-11-29 15:28:00');
INSERT INTO public.stock_movements VALUES (1124, 6, 8, 1, 'sale', -1, 79, 'Sale INV-20261129-0010', 'sale', 636, 2, '2026-11-29 15:41:00');
INSERT INTO public.stock_movements VALUES (1125, 9, 11, 1, 'sale', -4, 261, 'Sale INV-20261130-0001', 'sale', 637, 2, '2026-11-30 05:11:00');
INSERT INTO public.stock_movements VALUES (1126, 11, 13, 1, 'sale', -5, 211, 'Sale INV-20261130-0001', 'sale', 637, 2, '2026-11-30 05:11:00');
INSERT INTO public.stock_movements VALUES (1127, 12, 14, 1, 'sale', -2, 102, 'Sale INV-20261130-0001', 'sale', 637, 2, '2026-11-30 05:11:00');
INSERT INTO public.stock_movements VALUES (1128, 6, 8, 1, 'sale', -1, 78, 'Sale INV-20261130-0002', 'sale', 638, 2, '2026-11-30 05:51:00');
INSERT INTO public.stock_movements VALUES (1129, 10, 12, 1, 'sale', -3, 58, 'Sale INV-20261130-0002', 'sale', 638, 2, '2026-11-30 05:51:00');
INSERT INTO public.stock_movements VALUES (1130, 14, 16, 1, 'sale', -1, 80, 'Sale INV-20261130-0002', 'sale', 638, 2, '2026-11-30 05:51:00');
INSERT INTO public.stock_movements VALUES (1131, 5, 7, 1, 'sale', -1, 88, 'Sale INV-20261130-0003', 'sale', 639, 2, '2026-11-30 06:04:00');
INSERT INTO public.stock_movements VALUES (1132, 4, 5, 1, 'sale', -1, 83, 'Sale INV-20261130-0004', 'sale', 640, 1, '2026-11-30 11:32:00');
INSERT INTO public.stock_movements VALUES (1133, 7, 9, 1, 'sale', -2, 120, 'Sale INV-20261130-0005', 'sale', 641, 2, '2026-11-30 11:36:00');
INSERT INTO public.stock_movements VALUES (1134, 1, 1, 1, 'sale', -7, 407, 'Sale INV-20261130-0005', 'sale', 641, 2, '2026-11-30 11:36:00');
INSERT INTO public.stock_movements VALUES (1135, 2, 3, 1, 'sale', -3, 195, 'Sale INV-20261130-0006', 'sale', 642, 2, '2026-11-30 12:47:00');
INSERT INTO public.stock_movements VALUES (1136, 3, 4, 1, 'sale', -1, 59, 'Sale INV-20261130-0007', 'sale', 643, 2, '2026-11-30 13:13:00');
INSERT INTO public.stock_movements VALUES (1137, 17, 19, 1, 'sale', -1, 71, 'Sale INV-20261130-0008', 'sale', 644, 2, '2026-11-30 15:20:00');
INSERT INTO public.stock_movements VALUES (1138, 3, 4, 1, 'sale', -1, 58, 'Sale INV-20261201-0001', 'sale', 645, 2, '2026-12-01 04:14:00');
INSERT INTO public.stock_movements VALUES (1139, 11, 13, 1, 'sale', -5, 206, 'Sale INV-20261201-0002', 'sale', 646, 2, '2026-12-01 04:16:00');
INSERT INTO public.stock_movements VALUES (1140, 14, 16, 1, 'sale', -1, 79, 'Sale INV-20261201-0002', 'sale', 646, 2, '2026-12-01 04:16:00');
INSERT INTO public.stock_movements VALUES (1141, 17, 19, 1, 'sale', -1, 70, 'Sale INV-20261201-0002', 'sale', 646, 2, '2026-12-01 04:16:00');
INSERT INTO public.stock_movements VALUES (1142, 18, 21, 1, 'sale', -1, 38, 'Sale INV-20261201-0003', 'sale', 647, 1, '2026-12-01 05:56:00');
INSERT INTO public.stock_movements VALUES (1143, 5, 7, 1, 'sale', -1, 87, 'Sale INV-20261201-0004', 'sale', 648, 2, '2026-12-01 06:01:00');
INSERT INTO public.stock_movements VALUES (1144, 6, 8, 1, 'sale', -1, 77, 'Sale INV-20261201-0004', 'sale', 648, 2, '2026-12-01 06:01:00');
INSERT INTO public.stock_movements VALUES (1145, 10, 12, 1, 'sale', -3, 55, 'Sale INV-20261201-0004', 'sale', 648, 2, '2026-12-01 06:01:00');
INSERT INTO public.stock_movements VALUES (1146, 2, 3, 1, 'sale', -3, 192, 'Sale INV-20261201-0005', 'sale', 649, 2, '2026-12-01 06:03:00');
INSERT INTO public.stock_movements VALUES (1147, 9, 11, 1, 'sale', -4, 257, 'Sale INV-20261201-0005', 'sale', 649, 2, '2026-12-01 06:03:00');
INSERT INTO public.stock_movements VALUES (1148, 12, 14, 1, 'sale', -1, 101, 'Sale INV-20261201-0006', 'sale', 650, 2, '2026-12-01 11:16:00');
INSERT INTO public.stock_movements VALUES (1149, 4, 5, 1, 'sale', -2, 81, 'Sale INV-20261201-0007', 'sale', 651, 2, '2026-12-01 11:47:00');
INSERT INTO public.stock_movements VALUES (1150, 1, 1, 1, 'sale', -7, 400, 'Sale INV-20261201-0008', 'sale', 652, 2, '2026-12-01 12:02:00');
INSERT INTO public.stock_movements VALUES (1151, 7, 9, 1, 'sale', -2, 118, 'Sale INV-20261201-0009', 'sale', 653, 2, '2026-12-01 13:13:00');
INSERT INTO public.stock_movements VALUES (1152, 16, 18, 1, 'sale', -1, 28, 'Sale INV-20261201-0010', 'sale', 654, 2, '2026-12-01 13:53:00');
INSERT INTO public.stock_movements VALUES (1153, 1, 1, 1, 'sale', -7, 393, 'Sale INV-20261202-0001', 'sale', 655, 2, '2026-12-02 04:44:00');
INSERT INTO public.stock_movements VALUES (1154, 2, 3, 1, 'sale', -3, 189, 'Sale INV-20261202-0001', 'sale', 655, 2, '2026-12-02 04:44:00');
INSERT INTO public.stock_movements VALUES (1155, 9, 11, 1, 'sale', -4, 253, 'Sale INV-20261202-0001', 'sale', 655, 2, '2026-12-02 04:44:00');
INSERT INTO public.stock_movements VALUES (1156, 14, 16, 1, 'sale', -2, 77, 'Sale INV-20261202-0002', 'sale', 656, 2, '2026-12-02 04:55:00');
INSERT INTO public.stock_movements VALUES (1157, 10, 12, 1, 'sale', -3, 52, 'Sale INV-20261202-0003', 'sale', 657, 2, '2026-12-02 09:56:00');
INSERT INTO public.stock_movements VALUES (1158, 7, 9, 1, 'sale', -2, 116, 'Sale INV-20261202-0003', 'sale', 657, 2, '2026-12-02 09:56:00');
INSERT INTO public.stock_movements VALUES (1159, 19, 22, 1, 'sale', -1, 37, 'Sale INV-20261202-0004', 'sale', 658, 2, '2026-12-02 12:16:00');
INSERT INTO public.stock_movements VALUES (1160, 18, 21, 1, 'sale', -1, 37, 'Sale INV-20261202-0005', 'sale', 659, 2, '2026-12-02 12:55:00');
INSERT INTO public.stock_movements VALUES (1161, 11, 13, 1, 'sale', -5, 201, 'Sale INV-20261202-0005', 'sale', 659, 2, '2026-12-02 12:55:00');
INSERT INTO public.stock_movements VALUES (1162, 12, 14, 1, 'sale', -2, 99, 'Sale INV-20261202-0006', 'sale', 660, 1, '2026-12-02 14:10:00');
INSERT INTO public.stock_movements VALUES (1163, 6, 8, 1, 'sale', -1, 76, 'Sale INV-20261202-0007', 'sale', 661, 2, '2026-12-02 14:33:00');
INSERT INTO public.stock_movements VALUES (1164, 4, 5, 1, 'sale', -2, 79, 'Sale INV-20261202-0008', 'sale', 662, 2, '2026-12-02 14:41:00');
INSERT INTO public.stock_movements VALUES (1165, 5, 7, 1, 'sale', -2, 85, 'Sale INV-20261202-0008', 'sale', 662, 2, '2026-12-02 14:41:00');
INSERT INTO public.stock_movements VALUES (1166, 17, 19, 1, 'sale', -1, 69, 'Sale INV-20261202-0008', 'sale', 662, 2, '2026-12-02 14:41:00');
INSERT INTO public.stock_movements VALUES (1167, 3, 4, 1, 'sale', -2, 56, 'Sale INV-20261202-0009', 'sale', 663, 2, '2026-12-02 15:41:00');
INSERT INTO public.stock_movements VALUES (1168, 10, 12, 1, 'sale', -3, 49, 'Sale INV-20261203-0001', 'sale', 664, 2, '2026-12-03 06:19:00');
INSERT INTO public.stock_movements VALUES (1169, 5, 7, 1, 'sale', -1, 84, 'Sale INV-20261203-0001', 'sale', 664, 2, '2026-12-03 06:19:00');
INSERT INTO public.stock_movements VALUES (1170, 2, 3, 1, 'sale', -3, 186, 'Sale INV-20261203-0002', 'sale', 665, 1, '2026-12-03 07:41:00');
INSERT INTO public.stock_movements VALUES (1171, 12, 14, 1, 'sale', -2, 97, 'Sale INV-20261203-0002', 'sale', 665, 1, '2026-12-03 07:41:00');
INSERT INTO public.stock_movements VALUES (1172, 14, 16, 1, 'sale', -1, 76, 'Sale INV-20261203-0002', 'sale', 665, 1, '2026-12-03 07:41:00');
INSERT INTO public.stock_movements VALUES (1173, 1, 1, 1, 'sale', -7, 386, 'Sale INV-20261203-0003', 'sale', 666, 2, '2026-12-03 07:45:00');
INSERT INTO public.stock_movements VALUES (1174, 11, 13, 1, 'sale', -4, 197, 'Sale INV-20261203-0003', 'sale', 666, 2, '2026-12-03 07:45:00');
INSERT INTO public.stock_movements VALUES (1175, 4, 5, 1, 'sale', -1, 78, 'Sale INV-20261203-0004', 'sale', 667, 2, '2026-12-03 08:12:00');
INSERT INTO public.stock_movements VALUES (1176, 18, 21, 1, 'sale', -1, 36, 'Sale INV-20261203-0004', 'sale', 667, 2, '2026-12-03 08:12:00');
INSERT INTO public.stock_movements VALUES (1177, 17, 19, 1, 'sale', -1, 68, 'Sale INV-20261203-0004', 'sale', 667, 2, '2026-12-03 08:12:00');
INSERT INTO public.stock_movements VALUES (1178, 7, 9, 1, 'sale', -2, 114, 'Sale INV-20261203-0005', 'sale', 668, 2, '2026-12-03 12:36:00');
INSERT INTO public.stock_movements VALUES (1179, 3, 4, 1, 'sale', -2, 54, 'Sale INV-20261203-0005', 'sale', 668, 2, '2026-12-03 12:36:00');
INSERT INTO public.stock_movements VALUES (1180, 9, 11, 1, 'sale', -4, 249, 'Sale INV-20261203-0005', 'sale', 668, 2, '2026-12-03 12:36:00');
INSERT INTO public.stock_movements VALUES (1181, 6, 8, 1, 'sale', -1, 75, 'Sale INV-20261203-0006', 'sale', 669, 1, '2026-12-03 13:47:00');
INSERT INTO public.stock_movements VALUES (1182, 16, 18, 1, 'sale', -1, 27, 'Sale INV-20261203-0007', 'sale', 670, 2, '2026-12-03 13:51:00');
INSERT INTO public.stock_movements VALUES (1183, 2, 3, 1, 'sale', -3, 183, 'Sale INV-20261204-0001', 'sale', 671, 1, '2026-12-04 04:52:00');
INSERT INTO public.stock_movements VALUES (1184, 5, 7, 1, 'sale', -1, 83, 'Sale INV-20261204-0001', 'sale', 671, 1, '2026-12-04 04:52:00');
INSERT INTO public.stock_movements VALUES (1185, 6, 8, 1, 'sale', -1, 74, 'Sale INV-20261204-0002', 'sale', 672, 2, '2026-12-04 05:04:00');
INSERT INTO public.stock_movements VALUES (1186, 10, 12, 1, 'sale', -3, 46, 'Sale INV-20261204-0003', 'sale', 673, 2, '2026-12-04 06:21:00');
INSERT INTO public.stock_movements VALUES (1187, 1, 1, 1, 'sale', -7, 379, 'Sale INV-20261204-0004', 'sale', 674, 2, '2026-12-04 06:59:00');
INSERT INTO public.stock_movements VALUES (1188, 12, 14, 1, 'sale', -1, 96, 'Sale INV-20261204-0004', 'sale', 674, 2, '2026-12-04 06:59:00');
INSERT INTO public.stock_movements VALUES (1189, 14, 16, 1, 'sale', -1, 75, 'Sale INV-20261204-0005', 'sale', 675, 2, '2026-12-04 07:12:00');
INSERT INTO public.stock_movements VALUES (1190, 18, 21, 1, 'sale', -1, 35, 'Sale INV-20261204-0006', 'sale', 676, 2, '2026-12-04 07:50:00');
INSERT INTO public.stock_movements VALUES (1191, 9, 11, 1, 'sale', -4, 245, 'Sale INV-20261204-0007', 'sale', 677, 2, '2026-12-04 08:55:00');
INSERT INTO public.stock_movements VALUES (1192, 4, 5, 1, 'sale', -2, 76, 'Sale INV-20261204-0008', 'sale', 678, 2, '2026-12-04 09:03:00');
INSERT INTO public.stock_movements VALUES (1193, 16, 18, 1, 'sale', -1, 26, 'Sale INV-20261204-0009', 'sale', 679, 2, '2026-12-04 12:01:00');
INSERT INTO public.stock_movements VALUES (1194, 17, 19, 1, 'sale', -1, 67, 'Sale INV-20261204-0010', 'sale', 680, 2, '2026-12-04 12:28:00');
INSERT INTO public.stock_movements VALUES (1195, 7, 9, 1, 'sale', -2, 112, 'Sale INV-20261204-0011', 'sale', 681, 2, '2026-12-04 14:35:00');
INSERT INTO public.stock_movements VALUES (1196, 13, 15, 1, 'sale', -1, 12, 'Sale INV-20261204-0011', 'sale', 681, 2, '2026-12-04 14:35:00');
INSERT INTO public.stock_movements VALUES (1197, 3, 4, 1, 'sale', -1, 53, 'Sale INV-20261204-0011', 'sale', 681, 2, '2026-12-04 14:35:00');
INSERT INTO public.stock_movements VALUES (1198, 11, 13, 1, 'sale', -5, 192, 'Sale INV-20261204-0012', 'sale', 682, 1, '2026-12-04 15:41:00');
INSERT INTO public.stock_movements VALUES (1199, 12, 14, 1, 'sale', -1, 95, 'Sale INV-20261205-0001', 'sale', 683, 2, '2026-12-05 06:04:00');
INSERT INTO public.stock_movements VALUES (1200, 11, 13, 1, 'sale', -3, 189, 'Sale INV-20261205-0001', 'sale', 683, 2, '2026-12-05 06:04:00');
INSERT INTO public.stock_movements VALUES (1201, 5, 7, 1, 'sale', -1, 82, 'Sale INV-20261205-0002', 'sale', 684, 2, '2026-12-05 06:45:00');
INSERT INTO public.stock_movements VALUES (1202, 7, 9, 1, 'sale', -1, 111, 'Sale INV-20261205-0003', 'sale', 685, 2, '2026-12-05 07:06:00');
INSERT INTO public.stock_movements VALUES (1203, 2, 3, 1, 'sale', -2, 181, 'Sale INV-20261205-0003', 'sale', 685, 2, '2026-12-05 07:06:00');
INSERT INTO public.stock_movements VALUES (1204, 3, 4, 1, 'sale', -1, 52, 'Sale INV-20261205-0004', 'sale', 686, 1, '2026-12-05 08:26:00');
INSERT INTO public.stock_movements VALUES (1205, 17, 19, 1, 'sale', -1, 66, 'Sale INV-20261205-0004', 'sale', 686, 1, '2026-12-05 08:26:00');
INSERT INTO public.stock_movements VALUES (1206, 9, 11, 1, 'sale', -3, 242, 'Sale INV-20261205-0004', 'sale', 686, 1, '2026-12-05 08:26:00');
INSERT INTO public.stock_movements VALUES (1207, 6, 8, 1, 'sale', -1, 73, 'Sale INV-20261205-0005', 'sale', 687, 2, '2026-12-05 08:51:00');
INSERT INTO public.stock_movements VALUES (1208, 1, 1, 1, 'sale', -6, 373, 'Sale INV-20261205-0005', 'sale', 687, 2, '2026-12-05 08:51:00');
INSERT INTO public.stock_movements VALUES (1209, 14, 16, 1, 'sale', -1, 74, 'Sale INV-20261205-0006', 'sale', 688, 2, '2026-12-05 09:52:00');
INSERT INTO public.stock_movements VALUES (1210, 10, 12, 1, 'sale', -3, 43, 'Sale INV-20261205-0006', 'sale', 688, 2, '2026-12-05 09:52:00');
INSERT INTO public.stock_movements VALUES (1211, 4, 5, 1, 'sale', -2, 74, 'Sale INV-20261205-0007', 'sale', 689, 1, '2026-12-05 12:15:00');
INSERT INTO public.stock_movements VALUES (1212, 2, 3, 1, 'sale', -2, 179, 'Sale INV-20261206-0001', 'sale', 690, 2, '2026-12-06 06:22:00');
INSERT INTO public.stock_movements VALUES (1213, 7, 9, 1, 'sale', -1, 110, 'Sale INV-20261206-0002', 'sale', 691, 2, '2026-12-06 07:20:00');
INSERT INTO public.stock_movements VALUES (1214, 5, 7, 1, 'sale', -1, 81, 'Sale INV-20261206-0002', 'sale', 691, 2, '2026-12-06 07:20:00');
INSERT INTO public.stock_movements VALUES (1215, 3, 4, 1, 'sale', -1, 51, 'Sale INV-20261206-0003', 'sale', 692, 2, '2026-12-06 07:40:00');
INSERT INTO public.stock_movements VALUES (1216, 1, 1, 1, 'sale', -5, 368, 'Sale INV-20261206-0004', 'sale', 693, 2, '2026-12-06 08:55:00');
INSERT INTO public.stock_movements VALUES (1217, 9, 11, 1, 'sale', -3, 239, 'Sale INV-20261206-0004', 'sale', 693, 2, '2026-12-06 08:55:00');
INSERT INTO public.stock_movements VALUES (1218, 14, 16, 1, 'sale', -1, 73, 'Sale INV-20261206-0004', 'sale', 693, 2, '2026-12-06 08:55:00');
INSERT INTO public.stock_movements VALUES (1219, 6, 8, 1, 'sale', -1, 72, 'Sale INV-20261206-0005', 'sale', 694, 2, '2026-12-06 09:34:00');
INSERT INTO public.stock_movements VALUES (1220, 11, 13, 1, 'sale', -3, 186, 'Sale INV-20261206-0006', 'sale', 695, 2, '2026-12-06 10:21:00');
INSERT INTO public.stock_movements VALUES (1221, 10, 12, 1, 'sale', -2, 41, 'Sale INV-20261206-0006', 'sale', 695, 2, '2026-12-06 10:21:00');
INSERT INTO public.stock_movements VALUES (1222, 17, 19, 1, 'sale', -1, 65, 'Sale INV-20261206-0006', 'sale', 695, 2, '2026-12-06 10:21:00');
INSERT INTO public.stock_movements VALUES (1223, 12, 14, 1, 'sale', -1, 94, 'Sale INV-20261206-0007', 'sale', 696, 2, '2026-12-06 12:44:00');
INSERT INTO public.stock_movements VALUES (1224, 4, 5, 1, 'sale', -1, 73, 'Sale INV-20261206-0008', 'sale', 697, 2, '2026-12-06 15:22:00');
INSERT INTO public.stock_movements VALUES (1225, 7, 9, 1, 'sale', -2, 108, 'Sale INV-20261207-0001', 'sale', 698, 2, '2026-12-07 04:29:00');
INSERT INTO public.stock_movements VALUES (1226, 5, 7, 1, 'sale', -1, 80, 'Sale INV-20261207-0002', 'sale', 699, 1, '2026-12-07 04:49:00');
INSERT INTO public.stock_movements VALUES (1227, 17, 19, 1, 'sale', -1, 64, 'Sale INV-20261207-0002', 'sale', 699, 1, '2026-12-07 04:49:00');
INSERT INTO public.stock_movements VALUES (1228, 12, 14, 1, 'sale', -1, 93, 'Sale INV-20261207-0003', 'sale', 700, 2, '2026-12-07 06:07:00');
INSERT INTO public.stock_movements VALUES (1229, 3, 4, 1, 'sale', -1, 50, 'Sale INV-20261207-0003', 'sale', 700, 2, '2026-12-07 06:07:00');
INSERT INTO public.stock_movements VALUES (1230, 4, 5, 1, 'sale', -2, 71, 'Sale INV-20261207-0003', 'sale', 700, 2, '2026-12-07 06:07:00');
INSERT INTO public.stock_movements VALUES (1231, 9, 11, 1, 'sale', -4, 235, 'Sale INV-20261207-0004', 'sale', 701, 2, '2026-12-07 06:46:00');
INSERT INTO public.stock_movements VALUES (1232, 16, 18, 1, 'sale', -1, 25, 'Sale INV-20261207-0004', 'sale', 701, 2, '2026-12-07 06:46:00');
INSERT INTO public.stock_movements VALUES (1233, 11, 13, 1, 'sale', -5, 181, 'Sale INV-20261207-0005', 'sale', 702, 2, '2026-12-07 10:05:00');
INSERT INTO public.stock_movements VALUES (1234, 6, 8, 1, 'sale', -1, 71, 'Sale INV-20261207-0006', 'sale', 703, 2, '2026-12-07 13:55:00');
INSERT INTO public.stock_movements VALUES (1235, 18, 21, 1, 'sale', -1, 34, 'Sale INV-20261207-0006', 'sale', 703, 2, '2026-12-07 13:55:00');
INSERT INTO public.stock_movements VALUES (1236, 1, 1, 1, 'sale', -7, 361, 'Sale INV-20261207-0007', 'sale', 704, 2, '2026-12-07 14:43:00');
INSERT INTO public.stock_movements VALUES (1237, 2, 3, 1, 'sale', -3, 176, 'Sale INV-20261207-0008', 'sale', 705, 2, '2026-12-07 15:50:00');
INSERT INTO public.stock_movements VALUES (1238, 14, 16, 1, 'sale', -1, 72, 'Sale INV-20261207-0008', 'sale', 705, 2, '2026-12-07 15:50:00');
INSERT INTO public.stock_movements VALUES (1239, 10, 12, 1, 'sale', -3, 38, 'Sale INV-20261207-0008', 'sale', 705, 2, '2026-12-07 15:50:00');
INSERT INTO public.stock_movements VALUES (1240, 10, 12, 1, 'sale', -3, 35, 'Sale INV-20261208-0001', 'sale', 706, 2, '2026-12-08 05:38:00');
INSERT INTO public.stock_movements VALUES (1241, 5, 7, 1, 'sale', -1, 79, 'Sale INV-20261208-0002', 'sale', 707, 2, '2026-12-08 06:56:00');
INSERT INTO public.stock_movements VALUES (1242, 1, 1, 1, 'sale', -7, 354, 'Sale INV-20261208-0002', 'sale', 707, 2, '2026-12-08 06:56:00');
INSERT INTO public.stock_movements VALUES (1243, 19, 22, 1, 'sale', -1, 36, 'Sale INV-20261208-0003', 'sale', 708, 2, '2026-12-08 09:56:00');
INSERT INTO public.stock_movements VALUES (1244, 3, 4, 1, 'sale', -1, 49, 'Sale INV-20261208-0003', 'sale', 708, 2, '2026-12-08 09:56:00');
INSERT INTO public.stock_movements VALUES (1245, 6, 8, 1, 'sale', -1, 70, 'Sale INV-20261208-0003', 'sale', 708, 2, '2026-12-08 09:56:00');
INSERT INTO public.stock_movements VALUES (1246, 18, 21, 1, 'sale', -1, 33, 'Sale INV-20261208-0004', 'sale', 709, 1, '2026-12-08 11:15:00');
INSERT INTO public.stock_movements VALUES (1247, 2, 3, 1, 'sale', -3, 173, 'Sale INV-20261208-0005', 'sale', 710, 2, '2026-12-08 11:21:00');
INSERT INTO public.stock_movements VALUES (1248, 12, 14, 1, 'sale', -2, 91, 'Sale INV-20261208-0005', 'sale', 710, 2, '2026-12-08 11:21:00');
INSERT INTO public.stock_movements VALUES (1249, 14, 16, 1, 'sale', -1, 71, 'Sale INV-20261208-0005', 'sale', 710, 2, '2026-12-08 11:21:00');
INSERT INTO public.stock_movements VALUES (1250, 11, 13, 1, 'sale', -5, 176, 'Sale INV-20261208-0006', 'sale', 711, 2, '2026-12-08 12:00:00');
INSERT INTO public.stock_movements VALUES (1251, 9, 11, 1, 'sale', -4, 231, 'Sale INV-20261208-0007', 'sale', 712, 2, '2026-12-08 12:37:00');
INSERT INTO public.stock_movements VALUES (1252, 4, 5, 1, 'sale', -1, 70, 'Sale INV-20261208-0008', 'sale', 713, 2, '2026-12-08 13:53:00');
INSERT INTO public.stock_movements VALUES (1253, 17, 19, 1, 'sale', -1, 63, 'Sale INV-20261208-0008', 'sale', 713, 2, '2026-12-08 13:53:00');
INSERT INTO public.stock_movements VALUES (1254, 16, 18, 1, 'sale', -1, 24, 'Sale INV-20261208-0009', 'sale', 714, 2, '2026-12-08 15:26:00');
INSERT INTO public.stock_movements VALUES (1255, 7, 9, 1, 'sale', -2, 106, 'Sale INV-20261208-0010', 'sale', 715, 2, '2026-12-08 15:50:00');
INSERT INTO public.stock_movements VALUES (1256, 11, 13, 1, 'sale', -4, 172, 'Sale INV-20261209-0001', 'sale', 716, 2, '2026-12-09 05:58:00');
INSERT INTO public.stock_movements VALUES (1257, 1, 1, 1, 'sale', -7, 347, 'Sale INV-20261209-0001', 'sale', 716, 2, '2026-12-09 05:58:00');
INSERT INTO public.stock_movements VALUES (1258, 3, 4, 1, 'sale', -1, 48, 'Sale INV-20261209-0001', 'sale', 716, 2, '2026-12-09 05:58:00');
INSERT INTO public.stock_movements VALUES (1259, 12, 14, 1, 'sale', -2, 89, 'Sale INV-20261209-0002', 'sale', 717, 2, '2026-12-09 07:51:00');
INSERT INTO public.stock_movements VALUES (1260, 2, 3, 1, 'sale', -3, 170, 'Sale INV-20261209-0002', 'sale', 717, 2, '2026-12-09 07:51:00');
INSERT INTO public.stock_movements VALUES (1261, 17, 19, 1, 'sale', -1, 62, 'Sale INV-20261209-0002', 'sale', 717, 2, '2026-12-09 07:51:00');
INSERT INTO public.stock_movements VALUES (1262, 9, 11, 1, 'sale', -4, 227, 'Sale INV-20261209-0003', 'sale', 718, 1, '2026-12-09 10:09:00');
INSERT INTO public.stock_movements VALUES (1263, 6, 8, 1, 'sale', -1, 69, 'Sale INV-20261209-0003', 'sale', 718, 1, '2026-12-09 10:09:00');
INSERT INTO public.stock_movements VALUES (1264, 5, 7, 1, 'sale', -1, 78, 'Sale INV-20261209-0003', 'sale', 718, 1, '2026-12-09 10:09:00');
INSERT INTO public.stock_movements VALUES (1265, 14, 16, 1, 'sale', -2, 69, 'Sale INV-20261209-0004', 'sale', 719, 2, '2026-12-09 12:07:00');
INSERT INTO public.stock_movements VALUES (1266, 10, 12, 1, 'sale', -3, 32, 'Sale INV-20261209-0005', 'sale', 720, 2, '2026-12-09 15:28:00');
INSERT INTO public.stock_movements VALUES (1267, 4, 5, 1, 'sale', -2, 68, 'Sale INV-20261209-0005', 'sale', 720, 2, '2026-12-09 15:28:00');
INSERT INTO public.stock_movements VALUES (1268, 7, 9, 1, 'sale', -2, 104, 'Sale INV-20261209-0005', 'sale', 720, 2, '2026-12-09 15:28:00');
INSERT INTO public.stock_movements VALUES (1269, 9, 11, 1, 'sale', -4, 223, 'Sale INV-20261210-0001', 'sale', 721, 2, '2026-12-10 04:32:00');
INSERT INTO public.stock_movements VALUES (1270, 1, 1, 1, 'sale', -7, 340, 'Sale INV-20261210-0002', 'sale', 722, 2, '2026-12-10 04:54:00');
INSERT INTO public.stock_movements VALUES (1271, 5, 7, 1, 'sale', -1, 77, 'Sale INV-20261210-0003', 'sale', 723, 2, '2026-12-10 06:48:00');
INSERT INTO public.stock_movements VALUES (1272, 11, 13, 1, 'sale', -5, 167, 'Sale INV-20261210-0003', 'sale', 723, 2, '2026-12-10 06:48:00');
INSERT INTO public.stock_movements VALUES (1273, 17, 19, 1, 'sale', -1, 61, 'Sale INV-20261210-0004', 'sale', 724, 2, '2026-12-10 08:16:00');
INSERT INTO public.stock_movements VALUES (1274, 6, 8, 1, 'sale', -1, 68, 'Sale INV-20261210-0005', 'sale', 725, 2, '2026-12-10 11:33:00');
INSERT INTO public.stock_movements VALUES (1275, 7, 9, 1, 'sale', -2, 102, 'Sale INV-20261210-0005', 'sale', 725, 2, '2026-12-10 11:33:00');
INSERT INTO public.stock_movements VALUES (1276, 12, 14, 1, 'sale', -1, 88, 'Sale INV-20261210-0005', 'sale', 725, 2, '2026-12-10 11:33:00');
INSERT INTO public.stock_movements VALUES (1277, 10, 12, 1, 'sale', -4, 28, 'Sale INV-20261210-0006', 'sale', 726, 2, '2026-12-10 14:19:00');
INSERT INTO public.stock_movements VALUES (1278, 2, 3, 1, 'sale', -3, 167, 'Sale INV-20261210-0006', 'sale', 726, 2, '2026-12-10 14:19:00');
INSERT INTO public.stock_movements VALUES (1279, 3, 4, 1, 'sale', -1, 47, 'Sale INV-20261210-0006', 'sale', 726, 2, '2026-12-10 14:19:00');
INSERT INTO public.stock_movements VALUES (1280, 16, 18, 1, 'sale', -1, 23, 'Sale INV-20261210-0007', 'sale', 727, 2, '2026-12-10 15:16:00');
INSERT INTO public.stock_movements VALUES (1281, 4, 5, 1, 'sale', -1, 67, 'Sale INV-20261210-0008', 'sale', 728, 2, '2026-12-10 15:17:00');
INSERT INTO public.stock_movements VALUES (1282, 14, 16, 1, 'sale', -1, 68, 'Sale INV-20261210-0008', 'sale', 728, 2, '2026-12-10 15:17:00');
INSERT INTO public.stock_movements VALUES (1284, 3, 4, 1, 'sale', -1, 46, 'Sale INV-20261211-0001', 'sale', 729, 2, '2026-12-11 07:51:00');
INSERT INTO public.stock_movements VALUES (1285, 10, 12, 1, 'sale', -4, 24, 'Sale INV-20261211-0002', 'sale', 730, 2, '2026-12-11 09:12:00');
INSERT INTO public.stock_movements VALUES (1286, 12, 14, 1, 'sale', -1, 87, 'Sale INV-20261211-0003', 'sale', 731, 2, '2026-12-11 09:30:00');
INSERT INTO public.stock_movements VALUES (1287, 7, 9, 1, 'sale', -2, 100, 'Sale INV-20261211-0003', 'sale', 731, 2, '2026-12-11 09:30:00');
INSERT INTO public.stock_movements VALUES (1288, 14, 16, 1, 'sale', -1, 67, 'Sale INV-20261211-0003', 'sale', 731, 2, '2026-12-11 09:30:00');
INSERT INTO public.stock_movements VALUES (1289, 1, 1, 1, 'sale', -7, 333, 'Sale INV-20261211-0004', 'sale', 732, 2, '2026-12-11 09:44:00');
INSERT INTO public.stock_movements VALUES (1290, 11, 13, 1, 'sale', -5, 162, 'Sale INV-20261211-0005', 'sale', 733, 2, '2026-12-11 10:12:00');
INSERT INTO public.stock_movements VALUES (1291, 17, 19, 1, 'sale', -1, 60, 'Sale INV-20261211-0005', 'sale', 733, 2, '2026-12-11 10:12:00');
INSERT INTO public.stock_movements VALUES (1292, 6, 8, 1, 'sale', -1, 49, 'Sale INV-20261211-0006', 'sale', 734, 2, '2026-12-11 13:08:00');
INSERT INTO public.stock_movements VALUES (1293, 2, 3, 1, 'sale', -3, 164, 'Sale INV-20261211-0007', 'sale', 735, 2, '2026-12-11 15:13:00');
INSERT INTO public.stock_movements VALUES (1294, 5, 7, 1, 'sale', -1, 76, 'Sale INV-20261211-0007', 'sale', 735, 2, '2026-12-11 15:13:00');
INSERT INTO public.stock_movements VALUES (1295, 18, 21, 1, 'sale', -1, 32, 'Sale INV-20261211-0007', 'sale', 735, 2, '2026-12-11 15:13:00');
INSERT INTO public.stock_movements VALUES (1296, 9, 11, 1, 'sale', -4, 219, 'Sale INV-20261211-0008', 'sale', 736, 2, '2026-12-11 15:17:00');
INSERT INTO public.stock_movements VALUES (1297, 4, 5, 1, 'sale', -1, 66, 'Sale INV-20261211-0009', 'sale', 737, 2, '2026-12-11 15:52:00');
INSERT INTO public.stock_movements VALUES (1298, 4, 5, 1, 'sale', -1, 65, 'Sale INV-20261212-0001', 'sale', 738, 2, '2026-12-12 06:43:00');
INSERT INTO public.stock_movements VALUES (1299, 12, 14, 1, 'sale', -1, 86, 'Sale INV-20261212-0002', 'sale', 739, 2, '2026-12-12 08:01:00');
INSERT INTO public.stock_movements VALUES (1300, 3, 4, 1, 'sale', -1, 45, 'Sale INV-20261212-0003', 'sale', 740, 2, '2026-12-12 09:21:00');
INSERT INTO public.stock_movements VALUES (1301, 16, 18, 1, 'sale', -1, 22, 'Sale INV-20261212-0004', 'sale', 741, 2, '2026-12-12 10:55:00');
INSERT INTO public.stock_movements VALUES (1302, 11, 13, 1, 'sale', -4, 158, 'Sale INV-20261212-0005', 'sale', 742, 2, '2026-12-12 11:02:00');
INSERT INTO public.stock_movements VALUES (1303, 2, 3, 1, 'sale', -3, 161, 'Sale INV-20261212-0006', 'sale', 743, 1, '2026-12-12 11:25:00');
INSERT INTO public.stock_movements VALUES (1304, 5, 7, 1, 'sale', -1, 75, 'Sale INV-20261212-0006', 'sale', 743, 1, '2026-12-12 11:25:00');
INSERT INTO public.stock_movements VALUES (1305, 7, 9, 1, 'sale', -2, 98, 'Sale INV-20261212-0007', 'sale', 744, 2, '2026-12-12 11:55:00');
INSERT INTO public.stock_movements VALUES (1306, 6, 8, 1, 'sale', -1, 48, 'Sale INV-20261212-0007', 'sale', 744, 2, '2026-12-12 11:55:00');
INSERT INTO public.stock_movements VALUES (1307, 1, 1, 1, 'sale', -6, 327, 'Sale INV-20261212-0008', 'sale', 745, 2, '2026-12-12 12:28:00');
INSERT INTO public.stock_movements VALUES (1308, 17, 19, 1, 'sale', -1, 59, 'Sale INV-20261212-0009', 'sale', 746, 2, '2026-12-12 12:54:00');
INSERT INTO public.stock_movements VALUES (1309, 9, 11, 1, 'sale', -3, 216, 'Sale INV-20261212-0010', 'sale', 747, 1, '2026-12-12 14:59:00');
INSERT INTO public.stock_movements VALUES (1310, 10, 12, 1, 'sale', -3, 21, 'Sale INV-20261212-0011', 'sale', 748, 2, '2026-12-12 15:27:00');
INSERT INTO public.stock_movements VALUES (1311, 14, 16, 1, 'sale', -1, 66, 'Sale INV-20261212-0011', 'sale', 748, 2, '2026-12-12 15:27:00');
INSERT INTO public.stock_movements VALUES (1312, 11, 13, 1, 'sale', -4, 154, 'Sale INV-20261213-0001', 'sale', 749, 2, '2026-12-13 05:32:00');
INSERT INTO public.stock_movements VALUES (1313, 18, 21, 1, 'sale', -1, 31, 'Sale INV-20261213-0001', 'sale', 749, 2, '2026-12-13 05:32:00');
INSERT INTO public.stock_movements VALUES (1314, 7, 9, 1, 'sale', -2, 96, 'Sale INV-20261213-0002', 'sale', 750, 2, '2026-12-13 08:40:00');
INSERT INTO public.stock_movements VALUES (1315, 3, 4, 1, 'sale', -1, 44, 'Sale INV-20261213-0003', 'sale', 751, 2, '2026-12-13 09:40:00');
INSERT INTO public.stock_movements VALUES (1316, 5, 7, 1, 'sale', -1, 74, 'Sale INV-20261213-0003', 'sale', 751, 2, '2026-12-13 09:40:00');
INSERT INTO public.stock_movements VALUES (1317, 4, 5, 1, 'sale', -1, 64, 'Sale INV-20261213-0003', 'sale', 751, 2, '2026-12-13 09:40:00');
INSERT INTO public.stock_movements VALUES (1318, 17, 19, 1, 'sale', -1, 58, 'Sale INV-20261213-0004', 'sale', 752, 2, '2026-12-13 11:29:00');
INSERT INTO public.stock_movements VALUES (1319, 12, 14, 1, 'sale', -1, 85, 'Sale INV-20261213-0005', 'sale', 753, 2, '2026-12-13 11:33:00');
INSERT INTO public.stock_movements VALUES (1320, 14, 16, 1, 'sale', -1, 65, 'Sale INV-20261213-0006', 'sale', 754, 2, '2026-12-13 12:38:00');
INSERT INTO public.stock_movements VALUES (1321, 10, 12, 1, 'sale', -3, 18, 'Sale INV-20261213-0006', 'sale', 754, 2, '2026-12-13 12:38:00');
INSERT INTO public.stock_movements VALUES (1322, 9, 11, 1, 'sale', -4, 212, 'Sale INV-20261213-0007', 'sale', 755, 2, '2026-12-13 14:54:00');
INSERT INTO public.stock_movements VALUES (1323, 1, 1, 1, 'sale', -6, 321, 'Sale INV-20261213-0007', 'sale', 755, 2, '2026-12-13 14:54:00');
INSERT INTO public.stock_movements VALUES (1324, 2, 3, 1, 'sale', -2, 159, 'Sale INV-20261213-0008', 'sale', 756, 2, '2026-12-13 15:47:00');
INSERT INTO public.stock_movements VALUES (1325, 10, 12, 1, 'sale', -3, 15, 'Sale INV-20261214-0001', 'sale', 757, 2, '2026-12-14 04:14:00');
INSERT INTO public.stock_movements VALUES (1326, 1, 1, 1, 'sale', -7, 314, 'Sale INV-20261214-0002', 'sale', 758, 2, '2026-12-14 04:21:00');
INSERT INTO public.stock_movements VALUES (1327, 9, 11, 1, 'sale', -4, 208, 'Sale INV-20261214-0003', 'sale', 759, 2, '2026-12-14 06:01:00');
INSERT INTO public.stock_movements VALUES (1328, 6, 8, 1, 'sale', -1, 47, 'Sale INV-20261214-0003', 'sale', 759, 2, '2026-12-14 06:01:00');
INSERT INTO public.stock_movements VALUES (1329, 7, 9, 1, 'sale', -2, 94, 'Sale INV-20261214-0003', 'sale', 759, 2, '2026-12-14 06:01:00');
INSERT INTO public.stock_movements VALUES (1330, 4, 5, 1, 'sale', -2, 62, 'Sale INV-20261214-0004', 'sale', 760, 2, '2026-12-14 07:23:00');
INSERT INTO public.stock_movements VALUES (1331, 5, 7, 1, 'sale', -1, 73, 'Sale INV-20261214-0004', 'sale', 760, 2, '2026-12-14 07:23:00');
INSERT INTO public.stock_movements VALUES (1332, 17, 19, 1, 'sale', -1, 57, 'Sale INV-20261214-0005', 'sale', 761, 2, '2026-12-14 08:49:00');
INSERT INTO public.stock_movements VALUES (1333, 12, 14, 1, 'sale', -2, 83, 'Sale INV-20261214-0006', 'sale', 762, 2, '2026-12-14 08:54:00');
INSERT INTO public.stock_movements VALUES (1334, 11, 13, 1, 'sale', -5, 149, 'Sale INV-20261214-0006', 'sale', 762, 2, '2026-12-14 08:54:00');
INSERT INTO public.stock_movements VALUES (1335, 3, 4, 1, 'sale', -2, 42, 'Sale INV-20261214-0007', 'sale', 763, 1, '2026-12-14 11:53:00');
INSERT INTO public.stock_movements VALUES (1336, 2, 3, 1, 'sale', -3, 156, 'Sale INV-20261214-0008', 'sale', 764, 2, '2026-12-14 14:14:00');
INSERT INTO public.stock_movements VALUES (1337, 14, 16, 1, 'sale', -2, 63, 'Sale INV-20261214-0008', 'sale', 764, 2, '2026-12-14 14:14:00');
INSERT INTO public.stock_movements VALUES (1338, 13, 15, 1, 'sale', -1, 11, 'Sale INV-20261214-0008', 'sale', 764, 2, '2026-12-14 14:14:00');
INSERT INTO public.stock_movements VALUES (1339, 11, 13, 1, 'sale', -5, 144, 'Sale INV-20261215-0001', 'sale', 765, 2, '2026-12-15 06:15:00');
INSERT INTO public.stock_movements VALUES (1340, 5, 7, 1, 'sale', -1, 72, 'Sale INV-20261215-0001', 'sale', 765, 2, '2026-12-15 06:15:00');
INSERT INTO public.stock_movements VALUES (1341, 3, 4, 1, 'sale', -1, 41, 'Sale INV-20261215-0001', 'sale', 765, 2, '2026-12-15 06:15:00');
INSERT INTO public.stock_movements VALUES (1342, 2, 3, 1, 'sale', -3, 153, 'Sale INV-20261215-0002', 'sale', 766, 2, '2026-12-15 06:32:00');
INSERT INTO public.stock_movements VALUES (1343, 7, 9, 1, 'sale', -2, 92, 'Sale INV-20261215-0003', 'sale', 767, 2, '2026-12-15 09:09:00');
INSERT INTO public.stock_movements VALUES (1344, 19, 22, 1, 'sale', -1, 35, 'Sale INV-20261215-0003', 'sale', 767, 2, '2026-12-15 09:09:00');
INSERT INTO public.stock_movements VALUES (1345, 17, 19, 1, 'sale', -1, 56, 'Sale INV-20261215-0003', 'sale', 767, 2, '2026-12-15 09:09:00');
INSERT INTO public.stock_movements VALUES (1346, 9, 11, 1, 'sale', -4, 204, 'Sale INV-20261215-0004', 'sale', 768, 2, '2026-12-15 09:20:00');
INSERT INTO public.stock_movements VALUES (1347, 4, 5, 1, 'sale', -1, 61, 'Sale INV-20261215-0005', 'sale', 769, 2, '2026-12-15 10:09:00');
INSERT INTO public.stock_movements VALUES (1348, 6, 8, 1, 'sale', -1, 46, 'Sale INV-20261215-0005', 'sale', 769, 2, '2026-12-15 10:09:00');
INSERT INTO public.stock_movements VALUES (1349, 14, 16, 1, 'sale', -1, 62, 'Sale INV-20261215-0006', 'sale', 770, 2, '2026-12-15 12:49:00');
INSERT INTO public.stock_movements VALUES (1350, 1, 1, 1, 'sale', -7, 307, 'Sale INV-20261215-0006', 'sale', 770, 2, '2026-12-15 12:49:00');
INSERT INTO public.stock_movements VALUES (1351, 10, 12, 1, 'sale', -4, 11, 'Sale INV-20261215-0007', 'sale', 771, 2, '2026-12-15 13:29:00');
INSERT INTO public.stock_movements VALUES (1352, 12, 14, 1, 'sale', -2, 81, 'Sale INV-20261215-0008', 'sale', 772, 2, '2026-12-15 13:54:00');
INSERT INTO public.stock_movements VALUES (1353, 18, 21, 1, 'sale', -1, 30, 'Sale INV-20261216-0001', 'sale', 773, 2, '2026-12-16 04:26:00');
INSERT INTO public.stock_movements VALUES (1354, 6, 8, 1, 'sale', -1, 45, 'Sale INV-20261216-0001', 'sale', 773, 2, '2026-12-16 04:26:00');
INSERT INTO public.stock_movements VALUES (1355, 1, 1, 1, 'sale', -7, 300, 'Sale INV-20261216-0002', 'sale', 774, 2, '2026-12-16 05:12:00');
INSERT INTO public.stock_movements VALUES (1356, 17, 19, 1, 'sale', -1, 55, 'Sale INV-20261216-0003', 'sale', 775, 2, '2026-12-16 06:03:00');
INSERT INTO public.stock_movements VALUES (1357, 4, 5, 1, 'sale', -1, 60, 'Sale INV-20261216-0004', 'sale', 776, 2, '2026-12-16 06:46:00');
INSERT INTO public.stock_movements VALUES (1358, 3, 4, 1, 'sale', -1, 40, 'Sale INV-20261216-0005', 'sale', 777, 2, '2026-12-16 07:36:00');
INSERT INTO public.stock_movements VALUES (1359, 13, 15, 1, 'sale', -1, 10, 'Sale INV-20261216-0006', 'sale', 778, 1, '2026-12-16 08:05:00');
INSERT INTO public.stock_movements VALUES (1360, 9, 11, 1, 'sale', -4, 200, 'Sale INV-20261216-0007', 'sale', 779, 2, '2026-12-16 09:31:00');
INSERT INTO public.stock_movements VALUES (1361, 7, 9, 1, 'sale', -2, 90, 'Sale INV-20261216-0008', 'sale', 780, 1, '2026-12-16 11:44:00');
INSERT INTO public.stock_movements VALUES (1362, 2, 3, 1, 'sale', -3, 150, 'Sale INV-20261216-0008', 'sale', 780, 1, '2026-12-16 11:44:00');
INSERT INTO public.stock_movements VALUES (1363, 10, 12, 1, 'sale', -3, 8, 'Sale INV-20261216-0008', 'sale', 780, 1, '2026-12-16 11:44:00');
INSERT INTO public.stock_movements VALUES (1364, 5, 7, 1, 'sale', -2, 70, 'Sale INV-20261216-0009', 'sale', 781, 2, '2026-12-16 12:21:00');
INSERT INTO public.stock_movements VALUES (1365, 14, 16, 1, 'sale', -2, 60, 'Sale INV-20261216-0010', 'sale', 782, 2, '2026-12-16 15:11:00');
INSERT INTO public.stock_movements VALUES (1366, 12, 14, 1, 'sale', -1, 80, 'Sale INV-20261216-0011', 'sale', 783, 2, '2026-12-16 15:41:00');
INSERT INTO public.stock_movements VALUES (1367, 11, 13, 1, 'sale', -4, 140, 'Sale INV-20261216-0011', 'sale', 783, 2, '2026-12-16 15:41:00');
INSERT INTO public.stock_movements VALUES (1368, 1, 24, 2, 'purchase', 431, 431, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1369, 1, 25, 2, 'purchase', 60, 60, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1370, 2, 26, 2, 'purchase', 290, 290, 'Demo seed: received on PO-DEMO-B2-003', 'purchase', 6, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1371, 4, 27, 2, 'purchase', 80, 80, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1372, 4, 28, 2, 'purchase', 12, 12, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1373, 6, 29, 2, 'purchase', 152, 152, 'Demo seed: received on PO-DEMO-B2-003', 'purchase', 6, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1374, 7, 30, 2, 'purchase', 295, 295, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1375, 8, 31, 2, 'purchase', 110, 110, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1376, 9, 32, 2, 'purchase', 544, 544, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1377, 10, 33, 2, 'purchase', 300, 300, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1378, 11, 34, 2, 'purchase', 40, 40, 'Demo seed: received on PO-DEMO-B2-003', 'purchase', 6, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1379, 12, 35, 2, 'purchase', 138, 138, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1380, 13, 36, 2, 'purchase', 16, 16, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1381, 14, 37, 2, 'purchase', 130, 130, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1382, 15, 38, 2, 'purchase', 82, 82, 'Demo seed: received on PO-DEMO-B2-003', 'purchase', 6, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1383, 16, 39, 2, 'purchase', 57, 57, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1384, 18, 40, 2, 'purchase', 96, 96, 'Demo seed: received on PO-DEMO-B2-003', 'purchase', 6, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1385, 19, 41, 2, 'purchase', 50, 50, 'Demo seed: received on PO-DEMO-B2-002', 'purchase', 5, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (1386, 20, 42, 2, 'purchase', 84, 84, 'Demo seed: received on PO-DEMO-B2-001', 'purchase', 4, 1, '2026-09-17 09:00:00');
INSERT INTO public.stock_movements VALUES (2348, 7, 30, 2, 'damaged', -6, 59, 'Demo: carton crushed in delivery', 'batch', NULL, 1, '2026-12-07 06:00:00');
INSERT INTO public.stock_movements VALUES (2428, 14, 37, 2, 'missing', -12, 38, 'Demo: count mismatch found at Branch 2', 'batch', NULL, 1, '2026-12-14 06:00:00');
INSERT INTO public.stock_movements VALUES (1387, 4, 27, 2, 'sale', -1, 79, 'Sale INV-20260918-0009', 'sale', 784, 1, '2026-09-18 05:45:00');
INSERT INTO public.stock_movements VALUES (1388, 18, 40, 2, 'sale', -1, 95, 'Sale INV-20260918-0010', 'sale', 785, 1, '2026-09-18 06:00:00');
INSERT INTO public.stock_movements VALUES (1389, 6, 29, 2, 'sale', -2, 150, 'Sale INV-20260918-0011', 'sale', 786, 1, '2026-09-18 09:48:00');
INSERT INTO public.stock_movements VALUES (1390, 9, 32, 2, 'sale', -5, 539, 'Sale INV-20260918-0012', 'sale', 787, 1, '2026-09-18 09:51:00');
INSERT INTO public.stock_movements VALUES (1391, 1, 24, 2, 'sale', -4, 427, 'Sale INV-20260918-0012', 'sale', 787, 1, '2026-09-18 09:51:00');
INSERT INTO public.stock_movements VALUES (1392, 14, 37, 2, 'sale', -1, 129, 'Sale INV-20260918-0012', 'sale', 787, 1, '2026-09-18 09:51:00');
INSERT INTO public.stock_movements VALUES (1393, 15, 38, 2, 'sale', -1, 81, 'Sale INV-20260918-0013', 'sale', 788, 1, '2026-09-18 12:20:00');
INSERT INTO public.stock_movements VALUES (1394, 12, 35, 2, 'sale', -2, 136, 'Sale INV-20260918-0014', 'sale', 789, 1, '2026-09-18 12:28:00');
INSERT INTO public.stock_movements VALUES (1395, 8, 31, 2, 'sale', -1, 109, 'Sale INV-20260918-0015', 'sale', 790, 1, '2026-09-18 13:13:00');
INSERT INTO public.stock_movements VALUES (1396, 20, 42, 2, 'sale', -1, 83, 'Sale INV-20260918-0016', 'sale', 791, 1, '2026-09-18 13:20:00');
INSERT INTO public.stock_movements VALUES (1397, 7, 30, 2, 'sale', -3, 292, 'Sale INV-20260918-0017', 'sale', 792, 1, '2026-09-18 13:59:00');
INSERT INTO public.stock_movements VALUES (1398, 10, 33, 2, 'sale', -2, 298, 'Sale INV-20260918-0017', 'sale', 792, 1, '2026-09-18 13:59:00');
INSERT INTO public.stock_movements VALUES (1399, 2, 26, 2, 'sale', -3, 287, 'Sale INV-20260918-0017', 'sale', 792, 1, '2026-09-18 13:59:00');
INSERT INTO public.stock_movements VALUES (1400, 16, 39, 2, 'sale', -1, 56, 'Sale INV-20260918-0018', 'sale', 793, 1, '2026-09-18 15:55:00');
INSERT INTO public.stock_movements VALUES (1401, 8, 31, 2, 'sale', -1, 108, 'Sale INV-20260919-0010', 'sale', 794, 1, '2026-09-19 04:04:00');
INSERT INTO public.stock_movements VALUES (1402, 4, 27, 2, 'sale', -1, 78, 'Sale INV-20260919-0011', 'sale', 795, 1, '2026-09-19 04:12:00');
INSERT INTO public.stock_movements VALUES (1403, 2, 26, 2, 'sale', -2, 285, 'Sale INV-20260919-0012', 'sale', 796, 1, '2026-09-19 06:34:00');
INSERT INTO public.stock_movements VALUES (1404, 6, 29, 2, 'sale', -1, 149, 'Sale INV-20260919-0013', 'sale', 797, 1, '2026-09-19 10:40:00');
INSERT INTO public.stock_movements VALUES (1405, 9, 32, 2, 'sale', -4, 535, 'Sale INV-20260919-0013', 'sale', 797, 1, '2026-09-19 10:40:00');
INSERT INTO public.stock_movements VALUES (1406, 7, 30, 2, 'sale', -2, 290, 'Sale INV-20260919-0013', 'sale', 797, 1, '2026-09-19 10:40:00');
INSERT INTO public.stock_movements VALUES (1407, 18, 40, 2, 'sale', -1, 94, 'Sale INV-20260919-0014', 'sale', 798, 1, '2026-09-19 10:51:00');
INSERT INTO public.stock_movements VALUES (1408, 14, 37, 2, 'sale', -1, 128, 'Sale INV-20260919-0014', 'sale', 798, 1, '2026-09-19 10:51:00');
INSERT INTO public.stock_movements VALUES (1409, 12, 35, 2, 'sale', -1, 135, 'Sale INV-20260919-0014', 'sale', 798, 1, '2026-09-19 10:51:00');
INSERT INTO public.stock_movements VALUES (1410, 1, 24, 2, 'sale', -3, 424, 'Sale INV-20260919-0015', 'sale', 799, 1, '2026-09-19 11:05:00');
INSERT INTO public.stock_movements VALUES (1411, 10, 33, 2, 'sale', -2, 296, 'Sale INV-20260919-0015', 'sale', 799, 1, '2026-09-19 11:05:00');
INSERT INTO public.stock_movements VALUES (1412, 9, 32, 2, 'sale', -4, 531, 'Sale INV-20260920-0009', 'sale', 800, 1, '2026-09-20 04:00:00');
INSERT INTO public.stock_movements VALUES (1413, 12, 35, 2, 'sale', -1, 134, 'Sale INV-20260920-0010', 'sale', 801, 1, '2026-09-20 06:05:00');
INSERT INTO public.stock_movements VALUES (1414, 16, 39, 2, 'sale', -1, 55, 'Sale INV-20260920-0010', 'sale', 801, 1, '2026-09-20 06:05:00');
INSERT INTO public.stock_movements VALUES (1415, 2, 26, 2, 'sale', -2, 283, 'Sale INV-20260920-0010', 'sale', 801, 1, '2026-09-20 06:05:00');
INSERT INTO public.stock_movements VALUES (1416, 6, 29, 2, 'sale', -1, 148, 'Sale INV-20260920-0011', 'sale', 802, 1, '2026-09-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1417, 18, 40, 2, 'sale', -1, 93, 'Sale INV-20260920-0011', 'sale', 802, 1, '2026-09-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1418, 14, 37, 2, 'sale', -1, 127, 'Sale INV-20260920-0011', 'sale', 802, 1, '2026-09-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1419, 7, 30, 2, 'sale', -2, 288, 'Sale INV-20260920-0012', 'sale', 803, 1, '2026-09-20 12:11:00');
INSERT INTO public.stock_movements VALUES (1420, 1, 24, 2, 'sale', -3, 421, 'Sale INV-20260920-0012', 'sale', 803, 1, '2026-09-20 12:11:00');
INSERT INTO public.stock_movements VALUES (1421, 8, 31, 2, 'sale', -1, 107, 'Sale INV-20260920-0013', 'sale', 804, 1, '2026-09-20 14:28:00');
INSERT INTO public.stock_movements VALUES (1422, 10, 33, 2, 'sale', -2, 294, 'Sale INV-20260920-0013', 'sale', 804, 1, '2026-09-20 14:28:00');
INSERT INTO public.stock_movements VALUES (1423, 7, 30, 2, 'sale', -3, 285, 'Sale INV-20260921-0013', 'sale', 805, 1, '2026-09-21 05:22:00');
INSERT INTO public.stock_movements VALUES (1424, 2, 26, 2, 'sale', -2, 281, 'Sale INV-20260921-0013', 'sale', 805, 1, '2026-09-21 05:22:00');
INSERT INTO public.stock_movements VALUES (1425, 15, 38, 2, 'sale', -1, 80, 'Sale INV-20260921-0014', 'sale', 806, 1, '2026-09-21 07:24:00');
INSERT INTO public.stock_movements VALUES (1426, 10, 33, 2, 'sale', -3, 291, 'Sale INV-20260921-0015', 'sale', 807, 1, '2026-09-21 07:29:00');
INSERT INTO public.stock_movements VALUES (1427, 14, 37, 2, 'sale', -1, 126, 'Sale INV-20260921-0015', 'sale', 807, 1, '2026-09-21 07:29:00');
INSERT INTO public.stock_movements VALUES (1428, 18, 40, 2, 'sale', -1, 92, 'Sale INV-20260921-0016', 'sale', 808, 1, '2026-09-21 08:46:00');
INSERT INTO public.stock_movements VALUES (1429, 8, 31, 2, 'sale', -1, 106, 'Sale INV-20260921-0017', 'sale', 809, 1, '2026-09-21 10:37:00');
INSERT INTO public.stock_movements VALUES (1430, 12, 35, 2, 'sale', -1, 133, 'Sale INV-20260921-0018', 'sale', 810, 1, '2026-09-21 11:24:00');
INSERT INTO public.stock_movements VALUES (1431, 1, 24, 2, 'sale', -4, 417, 'Sale INV-20260921-0019', 'sale', 811, 1, '2026-09-21 11:37:00');
INSERT INTO public.stock_movements VALUES (1432, 9, 32, 2, 'sale', -5, 526, 'Sale INV-20260921-0019', 'sale', 811, 1, '2026-09-21 11:37:00');
INSERT INTO public.stock_movements VALUES (1433, 6, 29, 2, 'sale', -1, 147, 'Sale INV-20260921-0020', 'sale', 812, 1, '2026-09-21 15:08:00');
INSERT INTO public.stock_movements VALUES (1434, 16, 39, 2, 'sale', -1, 54, 'Sale INV-20260921-0020', 'sale', 812, 1, '2026-09-21 15:08:00');
INSERT INTO public.stock_movements VALUES (1435, 4, 27, 2, 'sale', -1, 77, 'Sale INV-20260921-0020', 'sale', 812, 1, '2026-09-21 15:08:00');
INSERT INTO public.stock_movements VALUES (1436, 14, 37, 2, 'sale', -1, 125, 'Sale INV-20260922-0009', 'sale', 813, 1, '2026-09-22 04:28:00');
INSERT INTO public.stock_movements VALUES (1437, 16, 39, 2, 'sale', -1, 53, 'Sale INV-20260922-0010', 'sale', 814, 1, '2026-09-22 06:56:00');
INSERT INTO public.stock_movements VALUES (1438, 7, 30, 2, 'sale', -3, 282, 'Sale INV-20260922-0011', 'sale', 815, 1, '2026-09-22 08:25:00');
INSERT INTO public.stock_movements VALUES (1439, 6, 29, 2, 'sale', -1, 146, 'Sale INV-20260922-0011', 'sale', 815, 1, '2026-09-22 08:25:00');
INSERT INTO public.stock_movements VALUES (1440, 12, 35, 2, 'sale', -1, 132, 'Sale INV-20260922-0012', 'sale', 816, 1, '2026-09-22 09:33:00');
INSERT INTO public.stock_movements VALUES (1441, 18, 40, 2, 'sale', -1, 91, 'Sale INV-20260922-0013', 'sale', 817, 1, '2026-09-22 11:30:00');
INSERT INTO public.stock_movements VALUES (1442, 2, 26, 2, 'sale', -2, 279, 'Sale INV-20260922-0014', 'sale', 818, 1, '2026-09-22 11:49:00');
INSERT INTO public.stock_movements VALUES (1443, 9, 32, 2, 'sale', -5, 521, 'Sale INV-20260922-0014', 'sale', 818, 1, '2026-09-22 11:49:00');
INSERT INTO public.stock_movements VALUES (1444, 8, 31, 2, 'sale', -1, 105, 'Sale INV-20260922-0015', 'sale', 819, 1, '2026-09-22 12:33:00');
INSERT INTO public.stock_movements VALUES (1445, 10, 33, 2, 'sale', -3, 288, 'Sale INV-20260922-0015', 'sale', 819, 1, '2026-09-22 12:33:00');
INSERT INTO public.stock_movements VALUES (1446, 1, 24, 2, 'sale', -4, 413, 'Sale INV-20260922-0015', 'sale', 819, 1, '2026-09-22 12:33:00');
INSERT INTO public.stock_movements VALUES (1447, 4, 27, 2, 'sale', -1, 76, 'Sale INV-20260922-0016', 'sale', 820, 1, '2026-09-22 13:33:00');
INSERT INTO public.stock_movements VALUES (1448, 14, 37, 2, 'sale', -1, 124, 'Sale INV-20260923-0008', 'sale', 821, 1, '2026-09-23 05:36:00');
INSERT INTO public.stock_movements VALUES (1449, 4, 27, 2, 'sale', -1, 75, 'Sale INV-20260923-0009', 'sale', 822, 1, '2026-09-23 06:05:00');
INSERT INTO public.stock_movements VALUES (1450, 9, 32, 2, 'sale', -5, 516, 'Sale INV-20260923-0009', 'sale', 822, 1, '2026-09-23 06:05:00');
INSERT INTO public.stock_movements VALUES (1451, 8, 31, 2, 'sale', -1, 104, 'Sale INV-20260923-0010', 'sale', 823, 1, '2026-09-23 06:26:00');
INSERT INTO public.stock_movements VALUES (1452, 1, 24, 2, 'sale', -4, 409, 'Sale INV-20260923-0010', 'sale', 823, 1, '2026-09-23 06:26:00');
INSERT INTO public.stock_movements VALUES (1453, 2, 26, 2, 'sale', -2, 277, 'Sale INV-20260923-0011', 'sale', 824, 1, '2026-09-23 06:45:00');
INSERT INTO public.stock_movements VALUES (1454, 10, 33, 2, 'sale', -2, 286, 'Sale INV-20260923-0012', 'sale', 825, 1, '2026-09-23 07:20:00');
INSERT INTO public.stock_movements VALUES (1455, 6, 29, 2, 'sale', -1, 145, 'Sale INV-20260923-0012', 'sale', 825, 1, '2026-09-23 07:20:00');
INSERT INTO public.stock_movements VALUES (1456, 12, 35, 2, 'sale', -1, 131, 'Sale INV-20260923-0012', 'sale', 825, 1, '2026-09-23 07:20:00');
INSERT INTO public.stock_movements VALUES (1457, 7, 30, 2, 'sale', -3, 279, 'Sale INV-20260923-0013', 'sale', 826, 1, '2026-09-23 09:46:00');
INSERT INTO public.stock_movements VALUES (1458, 16, 39, 2, 'sale', -1, 52, 'Sale INV-20260923-0014', 'sale', 827, 1, '2026-09-23 15:27:00');
INSERT INTO public.stock_movements VALUES (1459, 2, 26, 2, 'sale', -2, 275, 'Sale INV-20260924-0007', 'sale', 828, 1, '2026-09-24 05:14:00');
INSERT INTO public.stock_movements VALUES (1460, 6, 29, 2, 'sale', -1, 144, 'Sale INV-20260924-0007', 'sale', 828, 1, '2026-09-24 05:14:00');
INSERT INTO public.stock_movements VALUES (1461, 16, 39, 2, 'sale', -1, 51, 'Sale INV-20260924-0007', 'sale', 828, 1, '2026-09-24 05:14:00');
INSERT INTO public.stock_movements VALUES (1462, 18, 40, 2, 'sale', -1, 90, 'Sale INV-20260924-0008', 'sale', 829, 1, '2026-09-24 05:25:00');
INSERT INTO public.stock_movements VALUES (1463, 1, 24, 2, 'sale', -4, 405, 'Sale INV-20260924-0008', 'sale', 829, 1, '2026-09-24 05:25:00');
INSERT INTO public.stock_movements VALUES (1464, 12, 35, 2, 'sale', -2, 129, 'Sale INV-20260924-0009', 'sale', 830, 1, '2026-09-24 06:45:00');
INSERT INTO public.stock_movements VALUES (1465, 14, 37, 2, 'sale', -1, 123, 'Sale INV-20260924-0010', 'sale', 831, 1, '2026-09-24 11:44:00');
INSERT INTO public.stock_movements VALUES (1466, 7, 30, 2, 'sale', -3, 276, 'Sale INV-20260924-0011', 'sale', 832, 1, '2026-09-24 12:32:00');
INSERT INTO public.stock_movements VALUES (1467, 15, 38, 2, 'sale', -1, 79, 'Sale INV-20260924-0011', 'sale', 832, 1, '2026-09-24 12:32:00');
INSERT INTO public.stock_movements VALUES (1468, 8, 31, 2, 'sale', -1, 103, 'Sale INV-20260924-0012', 'sale', 833, 1, '2026-09-24 14:36:00');
INSERT INTO public.stock_movements VALUES (1469, 10, 33, 2, 'sale', -2, 284, 'Sale INV-20260924-0012', 'sale', 833, 1, '2026-09-24 14:36:00');
INSERT INTO public.stock_movements VALUES (1470, 4, 27, 2, 'sale', -1, 74, 'Sale INV-20260924-0013', 'sale', 834, 1, '2026-09-24 14:43:00');
INSERT INTO public.stock_movements VALUES (1471, 9, 32, 2, 'sale', -5, 511, 'Sale INV-20260924-0013', 'sale', 834, 1, '2026-09-24 14:43:00');
INSERT INTO public.stock_movements VALUES (1472, 4, 27, 2, 'sale', -1, 73, 'Sale INV-20260925-0012', 'sale', 835, 1, '2026-09-25 04:14:00');
INSERT INTO public.stock_movements VALUES (1473, 9, 32, 2, 'sale', -5, 506, 'Sale INV-20260925-0013', 'sale', 836, 1, '2026-09-25 06:41:00');
INSERT INTO public.stock_movements VALUES (1474, 1, 24, 2, 'sale', -4, 401, 'Sale INV-20260925-0014', 'sale', 837, 1, '2026-09-25 06:47:00');
INSERT INTO public.stock_movements VALUES (1475, 7, 30, 2, 'sale', -3, 273, 'Sale INV-20260925-0014', 'sale', 837, 1, '2026-09-25 06:47:00');
INSERT INTO public.stock_movements VALUES (1476, 10, 33, 2, 'sale', -2, 282, 'Sale INV-20260925-0014', 'sale', 837, 1, '2026-09-25 06:47:00');
INSERT INTO public.stock_movements VALUES (1477, 18, 40, 2, 'sale', -1, 89, 'Sale INV-20260925-0015', 'sale', 838, 1, '2026-09-25 07:43:00');
INSERT INTO public.stock_movements VALUES (1478, 6, 29, 2, 'sale', -1, 143, 'Sale INV-20260925-0015', 'sale', 838, 1, '2026-09-25 07:43:00');
INSERT INTO public.stock_movements VALUES (1479, 14, 37, 2, 'sale', -1, 122, 'Sale INV-20260925-0016', 'sale', 839, 1, '2026-09-25 13:20:00');
INSERT INTO public.stock_movements VALUES (1480, 8, 31, 2, 'sale', -1, 102, 'Sale INV-20260925-0016', 'sale', 839, 1, '2026-09-25 13:20:00');
INSERT INTO public.stock_movements VALUES (1481, 2, 26, 2, 'sale', -3, 272, 'Sale INV-20260925-0017', 'sale', 840, 1, '2026-09-25 14:13:00');
INSERT INTO public.stock_movements VALUES (1482, 12, 35, 2, 'sale', -2, 127, 'Sale INV-20260925-0017', 'sale', 840, 1, '2026-09-25 14:13:00');
INSERT INTO public.stock_movements VALUES (1483, 10, 33, 2, 'sale', -2, 280, 'Sale INV-20260926-0011', 'sale', 841, 1, '2026-09-26 05:16:00');
INSERT INTO public.stock_movements VALUES (1484, 6, 29, 2, 'sale', -1, 142, 'Sale INV-20260926-0011', 'sale', 841, 1, '2026-09-26 05:16:00');
INSERT INTO public.stock_movements VALUES (1485, 16, 39, 2, 'sale', -1, 50, 'Sale INV-20260926-0012', 'sale', 842, 1, '2026-09-26 05:27:00');
INSERT INTO public.stock_movements VALUES (1486, 2, 26, 2, 'sale', -2, 270, 'Sale INV-20260926-0013', 'sale', 843, 1, '2026-09-26 10:25:00');
INSERT INTO public.stock_movements VALUES (1487, 12, 35, 2, 'sale', -1, 126, 'Sale INV-20260926-0014', 'sale', 844, 1, '2026-09-26 11:47:00');
INSERT INTO public.stock_movements VALUES (1488, 8, 31, 2, 'sale', -1, 101, 'Sale INV-20260926-0015', 'sale', 845, 1, '2026-09-26 12:45:00');
INSERT INTO public.stock_movements VALUES (1489, 1, 24, 2, 'sale', -4, 397, 'Sale INV-20260926-0016', 'sale', 846, 1, '2026-09-26 12:56:00');
INSERT INTO public.stock_movements VALUES (1490, 7, 30, 2, 'sale', -2, 271, 'Sale INV-20260926-0017', 'sale', 847, 1, '2026-09-26 14:41:00');
INSERT INTO public.stock_movements VALUES (1491, 9, 32, 2, 'sale', -4, 502, 'Sale INV-20260926-0018', 'sale', 848, 1, '2026-09-26 15:15:00');
INSERT INTO public.stock_movements VALUES (1492, 14, 37, 2, 'sale', -1, 121, 'Sale INV-20260926-0019', 'sale', 849, 1, '2026-09-26 15:42:00');
INSERT INTO public.stock_movements VALUES (1493, 20, 42, 2, 'sale', -1, 82, 'Sale INV-20260927-0010', 'sale', 850, 1, '2026-09-27 06:25:00');
INSERT INTO public.stock_movements VALUES (1494, 14, 37, 2, 'sale', -1, 120, 'Sale INV-20260927-0011', 'sale', 851, 1, '2026-09-27 08:35:00');
INSERT INTO public.stock_movements VALUES (1495, 16, 39, 2, 'sale', -1, 49, 'Sale INV-20260927-0011', 'sale', 851, 1, '2026-09-27 08:35:00');
INSERT INTO public.stock_movements VALUES (1496, 7, 30, 2, 'sale', -3, 268, 'Sale INV-20260927-0011', 'sale', 851, 1, '2026-09-27 08:35:00');
INSERT INTO public.stock_movements VALUES (1497, 2, 26, 2, 'sale', -2, 268, 'Sale INV-20260927-0012', 'sale', 852, 1, '2026-09-27 08:56:00');
INSERT INTO public.stock_movements VALUES (1498, 6, 29, 2, 'sale', -1, 141, 'Sale INV-20260927-0013', 'sale', 853, 1, '2026-09-27 10:43:00');
INSERT INTO public.stock_movements VALUES (1499, 15, 38, 2, 'sale', -1, 78, 'Sale INV-20260927-0013', 'sale', 853, 1, '2026-09-27 10:43:00');
INSERT INTO public.stock_movements VALUES (1500, 8, 31, 2, 'sale', -1, 100, 'Sale INV-20260927-0014', 'sale', 854, 1, '2026-09-27 12:48:00');
INSERT INTO public.stock_movements VALUES (1501, 10, 33, 2, 'sale', -2, 278, 'Sale INV-20260927-0014', 'sale', 854, 1, '2026-09-27 12:48:00');
INSERT INTO public.stock_movements VALUES (1502, 9, 32, 2, 'sale', -4, 498, 'Sale INV-20260927-0015', 'sale', 855, 1, '2026-09-27 13:22:00');
INSERT INTO public.stock_movements VALUES (1503, 12, 35, 2, 'sale', -1, 125, 'Sale INV-20260927-0016', 'sale', 856, 1, '2026-09-27 14:17:00');
INSERT INTO public.stock_movements VALUES (1504, 1, 24, 2, 'sale', -3, 394, 'Sale INV-20260927-0017', 'sale', 857, 1, '2026-09-27 16:00:00');
INSERT INTO public.stock_movements VALUES (1505, 4, 27, 2, 'sale', -1, 72, 'Sale INV-20260928-0008', 'sale', 858, 1, '2026-09-28 04:29:00');
INSERT INTO public.stock_movements VALUES (1506, 10, 33, 2, 'sale', -3, 275, 'Sale INV-20260928-0008', 'sale', 858, 1, '2026-09-28 04:29:00');
INSERT INTO public.stock_movements VALUES (1507, 16, 39, 2, 'sale', -1, 48, 'Sale INV-20260928-0008', 'sale', 858, 1, '2026-09-28 04:29:00');
INSERT INTO public.stock_movements VALUES (1508, 8, 31, 2, 'sale', -1, 99, 'Sale INV-20260928-0009', 'sale', 859, 1, '2026-09-28 05:22:00');
INSERT INTO public.stock_movements VALUES (1509, 14, 37, 2, 'sale', -1, 119, 'Sale INV-20260928-0010', 'sale', 860, 1, '2026-09-28 06:54:00');
INSERT INTO public.stock_movements VALUES (1510, 7, 30, 2, 'sale', -3, 265, 'Sale INV-20260928-0011', 'sale', 861, 1, '2026-09-28 12:43:00');
INSERT INTO public.stock_movements VALUES (1511, 12, 35, 2, 'sale', -1, 124, 'Sale INV-20260928-0011', 'sale', 861, 1, '2026-09-28 12:43:00');
INSERT INTO public.stock_movements VALUES (1512, 1, 24, 2, 'sale', -4, 390, 'Sale INV-20260928-0011', 'sale', 861, 1, '2026-09-28 12:43:00');
INSERT INTO public.stock_movements VALUES (1513, 2, 26, 2, 'sale', -3, 265, 'Sale INV-20260928-0012', 'sale', 862, 1, '2026-09-28 13:30:00');
INSERT INTO public.stock_movements VALUES (1514, 15, 38, 2, 'sale', -1, 77, 'Sale INV-20260928-0013', 'sale', 863, 1, '2026-09-28 14:50:00');
INSERT INTO public.stock_movements VALUES (1515, 6, 29, 2, 'sale', -1, 140, 'Sale INV-20260928-0013', 'sale', 863, 1, '2026-09-28 14:50:00');
INSERT INTO public.stock_movements VALUES (1516, 20, 42, 2, 'sale', -1, 81, 'Sale INV-20260928-0014', 'sale', 864, 1, '2026-09-28 14:59:00');
INSERT INTO public.stock_movements VALUES (1517, 18, 40, 2, 'sale', -1, 88, 'Sale INV-20260928-0015', 'sale', 865, 1, '2026-09-28 15:08:00');
INSERT INTO public.stock_movements VALUES (1518, 9, 32, 2, 'sale', -5, 493, 'Sale INV-20260928-0015', 'sale', 865, 1, '2026-09-28 15:08:00');
INSERT INTO public.stock_movements VALUES (1519, 2, 26, 2, 'sale', -3, 262, 'Sale INV-20260929-0009', 'sale', 866, 1, '2026-09-29 05:34:00');
INSERT INTO public.stock_movements VALUES (1520, 13, 36, 2, 'sale', -1, 15, 'Sale INV-20260929-0010', 'sale', 867, 1, '2026-09-29 06:08:00');
INSERT INTO public.stock_movements VALUES (1521, 8, 31, 2, 'sale', -1, 98, 'Sale INV-20260929-0010', 'sale', 867, 1, '2026-09-29 06:08:00');
INSERT INTO public.stock_movements VALUES (1522, 12, 35, 2, 'sale', -2, 122, 'Sale INV-20260929-0011', 'sale', 868, 1, '2026-09-29 06:10:00');
INSERT INTO public.stock_movements VALUES (1523, 16, 39, 2, 'sale', -1, 47, 'Sale INV-20260929-0012', 'sale', 869, 1, '2026-09-29 11:22:00');
INSERT INTO public.stock_movements VALUES (1524, 9, 32, 2, 'sale', -5, 488, 'Sale INV-20260929-0012', 'sale', 869, 1, '2026-09-29 11:22:00');
INSERT INTO public.stock_movements VALUES (1525, 6, 29, 2, 'sale', -1, 139, 'Sale INV-20260929-0012', 'sale', 869, 1, '2026-09-29 11:22:00');
INSERT INTO public.stock_movements VALUES (1526, 10, 33, 2, 'sale', -3, 272, 'Sale INV-20260929-0013', 'sale', 870, 1, '2026-09-29 11:39:00');
INSERT INTO public.stock_movements VALUES (1527, 1, 24, 2, 'sale', -4, 386, 'Sale INV-20260929-0013', 'sale', 870, 1, '2026-09-29 11:39:00');
INSERT INTO public.stock_movements VALUES (1528, 7, 30, 2, 'sale', -3, 262, 'Sale INV-20260929-0013', 'sale', 870, 1, '2026-09-29 11:39:00');
INSERT INTO public.stock_movements VALUES (1529, 14, 37, 2, 'sale', -1, 118, 'Sale INV-20260929-0014', 'sale', 871, 1, '2026-09-29 12:54:00');
INSERT INTO public.stock_movements VALUES (1530, 18, 40, 2, 'sale', -1, 87, 'Sale INV-20260929-0015', 'sale', 872, 1, '2026-09-29 14:01:00');
INSERT INTO public.stock_movements VALUES (1531, 20, 42, 2, 'sale', -1, 80, 'Sale INV-20260929-0015', 'sale', 872, 1, '2026-09-29 14:01:00');
INSERT INTO public.stock_movements VALUES (1532, 15, 38, 2, 'sale', -1, 76, 'Sale INV-20260929-0015', 'sale', 872, 1, '2026-09-29 14:01:00');
INSERT INTO public.stock_movements VALUES (1533, 6, 29, 2, 'sale', -1, 138, 'Sale INV-20260930-0010', 'sale', 873, 1, '2026-09-30 05:23:00');
INSERT INTO public.stock_movements VALUES (1534, 12, 35, 2, 'sale', -1, 121, 'Sale INV-20260930-0010', 'sale', 873, 1, '2026-09-30 05:23:00');
INSERT INTO public.stock_movements VALUES (1535, 7, 30, 2, 'sale', -3, 259, 'Sale INV-20260930-0010', 'sale', 873, 1, '2026-09-30 05:23:00');
INSERT INTO public.stock_movements VALUES (1536, 16, 39, 2, 'sale', -1, 46, 'Sale INV-20260930-0011', 'sale', 874, 1, '2026-09-30 07:52:00');
INSERT INTO public.stock_movements VALUES (1537, 18, 40, 2, 'sale', -1, 86, 'Sale INV-20260930-0011', 'sale', 874, 1, '2026-09-30 07:52:00');
INSERT INTO public.stock_movements VALUES (1538, 8, 31, 2, 'sale', -1, 97, 'Sale INV-20260930-0012', 'sale', 875, 1, '2026-09-30 08:45:00');
INSERT INTO public.stock_movements VALUES (1539, 14, 37, 2, 'sale', -1, 117, 'Sale INV-20260930-0012', 'sale', 875, 1, '2026-09-30 08:45:00');
INSERT INTO public.stock_movements VALUES (1540, 9, 32, 2, 'sale', -5, 483, 'Sale INV-20260930-0012', 'sale', 875, 1, '2026-09-30 08:45:00');
INSERT INTO public.stock_movements VALUES (1541, 2, 26, 2, 'sale', -2, 260, 'Sale INV-20260930-0013', 'sale', 876, 1, '2026-09-30 10:11:00');
INSERT INTO public.stock_movements VALUES (1542, 1, 24, 2, 'sale', -4, 382, 'Sale INV-20260930-0014', 'sale', 877, 1, '2026-09-30 12:06:00');
INSERT INTO public.stock_movements VALUES (1543, 15, 38, 2, 'sale', -1, 75, 'Sale INV-20260930-0015', 'sale', 878, 1, '2026-09-30 15:05:00');
INSERT INTO public.stock_movements VALUES (1544, 4, 27, 2, 'sale', -1, 71, 'Sale INV-20260930-0015', 'sale', 878, 1, '2026-09-30 15:05:00');
INSERT INTO public.stock_movements VALUES (1545, 10, 33, 2, 'sale', -3, 269, 'Sale INV-20260930-0015', 'sale', 878, 1, '2026-09-30 15:05:00');
INSERT INTO public.stock_movements VALUES (1546, 6, 29, 2, 'sale', -1, 137, 'Sale INV-20261001-0011', 'sale', 879, 1, '2026-10-01 04:32:00');
INSERT INTO public.stock_movements VALUES (1547, 12, 35, 2, 'sale', -1, 120, 'Sale INV-20261001-0011', 'sale', 879, 1, '2026-10-01 04:32:00');
INSERT INTO public.stock_movements VALUES (1548, 7, 30, 2, 'sale', -3, 256, 'Sale INV-20261001-0011', 'sale', 879, 1, '2026-10-01 04:32:00');
INSERT INTO public.stock_movements VALUES (1549, 8, 31, 2, 'sale', -1, 96, 'Sale INV-20261001-0012', 'sale', 880, 1, '2026-10-01 05:21:00');
INSERT INTO public.stock_movements VALUES (1550, 18, 40, 2, 'sale', -1, 85, 'Sale INV-20261001-0013', 'sale', 881, 1, '2026-10-01 05:22:00');
INSERT INTO public.stock_movements VALUES (1551, 9, 32, 2, 'sale', -5, 478, 'Sale INV-20261001-0013', 'sale', 881, 1, '2026-10-01 05:22:00');
INSERT INTO public.stock_movements VALUES (1552, 14, 37, 2, 'sale', -1, 116, 'Sale INV-20261001-0014', 'sale', 882, 1, '2026-10-01 05:29:00');
INSERT INTO public.stock_movements VALUES (1553, 1, 24, 2, 'sale', -4, 378, 'Sale INV-20261001-0014', 'sale', 882, 1, '2026-10-01 05:29:00');
INSERT INTO public.stock_movements VALUES (1554, 16, 39, 2, 'sale', -1, 45, 'Sale INV-20261001-0014', 'sale', 882, 1, '2026-10-01 05:29:00');
INSERT INTO public.stock_movements VALUES (1555, 20, 42, 2, 'sale', -1, 79, 'Sale INV-20261001-0015', 'sale', 883, 1, '2026-10-01 07:08:00');
INSERT INTO public.stock_movements VALUES (1556, 10, 33, 2, 'sale', -3, 266, 'Sale INV-20261001-0016', 'sale', 884, 1, '2026-10-01 09:39:00');
INSERT INTO public.stock_movements VALUES (1557, 2, 26, 2, 'sale', -2, 258, 'Sale INV-20261001-0016', 'sale', 884, 1, '2026-10-01 09:39:00');
INSERT INTO public.stock_movements VALUES (1558, 4, 27, 2, 'sale', -1, 70, 'Sale INV-20261001-0017', 'sale', 885, 1, '2026-10-01 10:29:00');
INSERT INTO public.stock_movements VALUES (1559, 6, 29, 2, 'sale', -1, 136, 'Sale INV-20261002-0012', 'sale', 886, 1, '2026-10-02 04:24:00');
INSERT INTO public.stock_movements VALUES (1560, 8, 31, 2, 'sale', -1, 95, 'Sale INV-20261002-0013', 'sale', 887, 1, '2026-10-02 05:47:00');
INSERT INTO public.stock_movements VALUES (1561, 14, 37, 2, 'sale', -1, 115, 'Sale INV-20261002-0013', 'sale', 887, 1, '2026-10-02 05:47:00');
INSERT INTO public.stock_movements VALUES (1562, 10, 33, 2, 'sale', -2, 264, 'Sale INV-20261002-0014', 'sale', 888, 1, '2026-10-02 10:35:00');
INSERT INTO public.stock_movements VALUES (1563, 2, 26, 2, 'sale', -3, 255, 'Sale INV-20261002-0014', 'sale', 888, 1, '2026-10-02 10:35:00');
INSERT INTO public.stock_movements VALUES (1564, 20, 42, 2, 'sale', -1, 78, 'Sale INV-20261002-0014', 'sale', 888, 1, '2026-10-02 10:35:00');
INSERT INTO public.stock_movements VALUES (1565, 7, 30, 2, 'sale', -3, 253, 'Sale INV-20261002-0015', 'sale', 889, 1, '2026-10-02 10:41:00');
INSERT INTO public.stock_movements VALUES (1566, 1, 24, 2, 'sale', -4, 374, 'Sale INV-20261002-0016', 'sale', 890, 1, '2026-10-02 11:51:00');
INSERT INTO public.stock_movements VALUES (1567, 16, 39, 2, 'sale', -1, 44, 'Sale INV-20261002-0016', 'sale', 890, 1, '2026-10-02 11:51:00');
INSERT INTO public.stock_movements VALUES (1568, 18, 40, 2, 'sale', -1, 84, 'Sale INV-20261002-0017', 'sale', 891, 1, '2026-10-02 12:13:00');
INSERT INTO public.stock_movements VALUES (1569, 9, 32, 2, 'sale', -5, 473, 'Sale INV-20261002-0018', 'sale', 892, 1, '2026-10-02 12:28:00');
INSERT INTO public.stock_movements VALUES (1570, 12, 35, 2, 'sale', -1, 119, 'Sale INV-20261002-0019', 'sale', 893, 1, '2026-10-02 15:48:00');
INSERT INTO public.stock_movements VALUES (1571, 4, 27, 2, 'sale', -1, 69, 'Sale INV-20261002-0019', 'sale', 893, 1, '2026-10-02 15:48:00');
INSERT INTO public.stock_movements VALUES (1572, 12, 35, 2, 'sale', -1, 118, 'Sale INV-20261003-0010', 'sale', 894, 1, '2026-10-03 05:44:00');
INSERT INTO public.stock_movements VALUES (1573, 14, 37, 2, 'sale', -1, 114, 'Sale INV-20261003-0011', 'sale', 895, 1, '2026-10-03 07:14:00');
INSERT INTO public.stock_movements VALUES (1574, 18, 40, 2, 'sale', -1, 83, 'Sale INV-20261003-0012', 'sale', 896, 1, '2026-10-03 08:48:00');
INSERT INTO public.stock_movements VALUES (1575, 20, 42, 2, 'sale', -1, 77, 'Sale INV-20261003-0013', 'sale', 897, 1, '2026-10-03 10:21:00');
INSERT INTO public.stock_movements VALUES (1576, 10, 33, 2, 'sale', -2, 262, 'Sale INV-20261003-0014', 'sale', 898, 1, '2026-10-03 10:22:00');
INSERT INTO public.stock_movements VALUES (1577, 7, 30, 2, 'sale', -3, 250, 'Sale INV-20261003-0014', 'sale', 898, 1, '2026-10-03 10:22:00');
INSERT INTO public.stock_movements VALUES (1578, 2, 26, 2, 'sale', -2, 253, 'Sale INV-20261003-0014', 'sale', 898, 1, '2026-10-03 10:22:00');
INSERT INTO public.stock_movements VALUES (1579, 6, 29, 2, 'sale', -1, 135, 'Sale INV-20261003-0015', 'sale', 899, 1, '2026-10-03 10:45:00');
INSERT INTO public.stock_movements VALUES (1580, 1, 24, 2, 'sale', -3, 371, 'Sale INV-20261003-0016', 'sale', 900, 1, '2026-10-03 15:05:00');
INSERT INTO public.stock_movements VALUES (1581, 9, 32, 2, 'sale', -4, 469, 'Sale INV-20261003-0017', 'sale', 901, 1, '2026-10-03 15:20:00');
INSERT INTO public.stock_movements VALUES (1582, 8, 31, 2, 'sale', -1, 94, 'Sale INV-20261003-0017', 'sale', 901, 1, '2026-10-03 15:20:00');
INSERT INTO public.stock_movements VALUES (1583, 1, 24, 2, 'sale', -3, 368, 'Sale INV-20261004-0011', 'sale', 902, 1, '2026-10-04 05:31:00');
INSERT INTO public.stock_movements VALUES (1584, 12, 35, 2, 'sale', -1, 117, 'Sale INV-20261004-0012', 'sale', 903, 1, '2026-10-04 06:13:00');
INSERT INTO public.stock_movements VALUES (1585, 16, 39, 2, 'sale', -1, 43, 'Sale INV-20261004-0013', 'sale', 904, 1, '2026-10-04 10:55:00');
INSERT INTO public.stock_movements VALUES (1586, 9, 32, 2, 'sale', -4, 465, 'Sale INV-20261004-0014', 'sale', 905, 1, '2026-10-04 11:04:00');
INSERT INTO public.stock_movements VALUES (1587, 10, 33, 2, 'sale', -2, 260, 'Sale INV-20261004-0014', 'sale', 905, 1, '2026-10-04 11:04:00');
INSERT INTO public.stock_movements VALUES (1588, 18, 40, 2, 'sale', -1, 82, 'Sale INV-20261004-0015', 'sale', 906, 1, '2026-10-04 11:24:00');
INSERT INTO public.stock_movements VALUES (1589, 6, 29, 2, 'sale', -1, 134, 'Sale INV-20261004-0016', 'sale', 907, 1, '2026-10-04 14:59:00');
INSERT INTO public.stock_movements VALUES (1590, 20, 42, 2, 'sale', -1, 76, 'Sale INV-20261004-0016', 'sale', 907, 1, '2026-10-04 14:59:00');
INSERT INTO public.stock_movements VALUES (1591, 2, 26, 2, 'sale', -2, 251, 'Sale INV-20261004-0017', 'sale', 908, 1, '2026-10-04 15:08:00');
INSERT INTO public.stock_movements VALUES (1592, 7, 30, 2, 'sale', -3, 247, 'Sale INV-20261004-0018', 'sale', 909, 1, '2026-10-04 15:23:00');
INSERT INTO public.stock_movements VALUES (1593, 4, 27, 2, 'sale', -1, 68, 'Sale INV-20261004-0018', 'sale', 909, 1, '2026-10-04 15:23:00');
INSERT INTO public.stock_movements VALUES (1594, 12, 35, 2, 'sale', -1, 116, 'Sale INV-20261005-0009', 'sale', 910, 1, '2026-10-05 04:42:00');
INSERT INTO public.stock_movements VALUES (1595, 14, 37, 2, 'sale', -1, 113, 'Sale INV-20261005-0010', 'sale', 911, 1, '2026-10-05 04:42:00');
INSERT INTO public.stock_movements VALUES (1596, 1, 24, 2, 'sale', -4, 364, 'Sale INV-20261005-0011', 'sale', 912, 1, '2026-10-05 06:06:00');
INSERT INTO public.stock_movements VALUES (1597, 8, 31, 2, 'sale', -1, 93, 'Sale INV-20261005-0011', 'sale', 912, 1, '2026-10-05 06:06:00');
INSERT INTO public.stock_movements VALUES (1598, 4, 27, 2, 'sale', -1, 67, 'Sale INV-20261005-0012', 'sale', 913, 1, '2026-10-05 09:15:00');
INSERT INTO public.stock_movements VALUES (1599, 2, 26, 2, 'sale', -3, 248, 'Sale INV-20261005-0012', 'sale', 913, 1, '2026-10-05 09:15:00');
INSERT INTO public.stock_movements VALUES (1600, 9, 32, 2, 'sale', -5, 460, 'Sale INV-20261005-0012', 'sale', 913, 1, '2026-10-05 09:15:00');
INSERT INTO public.stock_movements VALUES (1601, 15, 38, 2, 'sale', -1, 74, 'Sale INV-20261005-0013', 'sale', 914, 1, '2026-10-05 11:37:00');
INSERT INTO public.stock_movements VALUES (1602, 10, 33, 2, 'sale', -2, 258, 'Sale INV-20261005-0014', 'sale', 915, 1, '2026-10-05 13:23:00');
INSERT INTO public.stock_movements VALUES (1603, 7, 30, 2, 'sale', -3, 244, 'Sale INV-20261005-0014', 'sale', 915, 1, '2026-10-05 13:23:00');
INSERT INTO public.stock_movements VALUES (1604, 6, 29, 2, 'sale', -2, 132, 'Sale INV-20261005-0014', 'sale', 915, 1, '2026-10-05 13:23:00');
INSERT INTO public.stock_movements VALUES (1605, 18, 40, 2, 'sale', -1, 81, 'Sale INV-20261005-0015', 'sale', 916, 1, '2026-10-05 15:23:00');
INSERT INTO public.stock_movements VALUES (1606, 4, 27, 2, 'sale', -1, 66, 'Sale INV-20261006-0010', 'sale', 917, 1, '2026-10-06 05:57:00');
INSERT INTO public.stock_movements VALUES (1607, 14, 37, 2, 'sale', -1, 112, 'Sale INV-20261006-0010', 'sale', 917, 1, '2026-10-06 05:57:00');
INSERT INTO public.stock_movements VALUES (1608, 20, 42, 2, 'sale', -1, 75, 'Sale INV-20261006-0011', 'sale', 918, 1, '2026-10-06 07:18:00');
INSERT INTO public.stock_movements VALUES (1609, 9, 32, 2, 'sale', -5, 455, 'Sale INV-20261006-0012', 'sale', 919, 1, '2026-10-06 07:33:00');
INSERT INTO public.stock_movements VALUES (1610, 1, 24, 2, 'sale', -4, 360, 'Sale INV-20261006-0012', 'sale', 919, 1, '2026-10-06 07:33:00');
INSERT INTO public.stock_movements VALUES (1611, 16, 39, 2, 'sale', -1, 42, 'Sale INV-20261006-0012', 'sale', 919, 1, '2026-10-06 07:33:00');
INSERT INTO public.stock_movements VALUES (1612, 12, 35, 2, 'sale', -2, 114, 'Sale INV-20261006-0013', 'sale', 920, 1, '2026-10-06 10:21:00');
INSERT INTO public.stock_movements VALUES (1613, 8, 31, 2, 'sale', -1, 92, 'Sale INV-20261006-0013', 'sale', 920, 1, '2026-10-06 10:21:00');
INSERT INTO public.stock_movements VALUES (1614, 6, 29, 2, 'sale', -1, 131, 'Sale INV-20261006-0014', 'sale', 921, 1, '2026-10-06 11:47:00');
INSERT INTO public.stock_movements VALUES (1615, 7, 30, 2, 'sale', -3, 241, 'Sale INV-20261006-0014', 'sale', 921, 1, '2026-10-06 11:47:00');
INSERT INTO public.stock_movements VALUES (1616, 10, 33, 2, 'sale', -3, 255, 'Sale INV-20261006-0015', 'sale', 922, 1, '2026-10-06 14:25:00');
INSERT INTO public.stock_movements VALUES (1617, 13, 36, 2, 'sale', -1, 14, 'Sale INV-20261006-0015', 'sale', 922, 1, '2026-10-06 14:25:00');
INSERT INTO public.stock_movements VALUES (1618, 15, 38, 2, 'sale', -1, 73, 'Sale INV-20261006-0016', 'sale', 923, 1, '2026-10-06 15:35:00');
INSERT INTO public.stock_movements VALUES (1619, 2, 26, 2, 'sale', -3, 245, 'Sale INV-20261006-0016', 'sale', 923, 1, '2026-10-06 15:35:00');
INSERT INTO public.stock_movements VALUES (1620, 18, 40, 2, 'sale', -1, 80, 'Sale INV-20261006-0017', 'sale', 924, 1, '2026-10-06 15:42:00');
INSERT INTO public.stock_movements VALUES (1621, 12, 35, 2, 'sale', -1, 113, 'Sale INV-20261007-0009', 'sale', 925, 1, '2026-10-07 04:34:00');
INSERT INTO public.stock_movements VALUES (1622, 6, 29, 2, 'sale', -1, 130, 'Sale INV-20261007-0010', 'sale', 926, 1, '2026-10-07 06:42:00');
INSERT INTO public.stock_movements VALUES (1623, 10, 33, 2, 'sale', -2, 253, 'Sale INV-20261007-0010', 'sale', 926, 1, '2026-10-07 06:42:00');
INSERT INTO public.stock_movements VALUES (1624, 18, 40, 2, 'sale', -1, 79, 'Sale INV-20261007-0011', 'sale', 927, 1, '2026-10-07 09:11:00');
INSERT INTO public.stock_movements VALUES (1625, 9, 32, 2, 'sale', -5, 450, 'Sale INV-20261007-0011', 'sale', 927, 1, '2026-10-07 09:11:00');
INSERT INTO public.stock_movements VALUES (1626, 2, 26, 2, 'sale', -2, 243, 'Sale INV-20261007-0012', 'sale', 928, 1, '2026-10-07 11:07:00');
INSERT INTO public.stock_movements VALUES (1627, 16, 39, 2, 'sale', -1, 41, 'Sale INV-20261007-0012', 'sale', 928, 1, '2026-10-07 11:07:00');
INSERT INTO public.stock_movements VALUES (1628, 8, 31, 2, 'sale', -1, 91, 'Sale INV-20261007-0012', 'sale', 928, 1, '2026-10-07 11:07:00');
INSERT INTO public.stock_movements VALUES (1629, 7, 30, 2, 'sale', -3, 238, 'Sale INV-20261007-0013', 'sale', 929, 1, '2026-10-07 13:57:00');
INSERT INTO public.stock_movements VALUES (1630, 1, 24, 2, 'sale', -4, 356, 'Sale INV-20261007-0013', 'sale', 929, 1, '2026-10-07 13:57:00');
INSERT INTO public.stock_movements VALUES (1631, 4, 27, 2, 'sale', -1, 65, 'Sale INV-20261007-0013', 'sale', 929, 1, '2026-10-07 13:57:00');
INSERT INTO public.stock_movements VALUES (1632, 14, 37, 2, 'sale', -1, 111, 'Sale INV-20261007-0014', 'sale', 930, 1, '2026-10-07 14:27:00');
INSERT INTO public.stock_movements VALUES (1633, 2, 26, 2, 'sale', -3, 240, 'Sale INV-20261008-0012', 'sale', 931, 1, '2026-10-08 04:59:00');
INSERT INTO public.stock_movements VALUES (1634, 4, 27, 2, 'sale', -1, 64, 'Sale INV-20261008-0013', 'sale', 932, 1, '2026-10-08 05:47:00');
INSERT INTO public.stock_movements VALUES (1635, 14, 37, 2, 'sale', -1, 110, 'Sale INV-20261008-0014', 'sale', 933, 1, '2026-10-08 06:25:00');
INSERT INTO public.stock_movements VALUES (1636, 10, 33, 2, 'sale', -3, 250, 'Sale INV-20261008-0015', 'sale', 934, 1, '2026-10-08 11:56:00');
INSERT INTO public.stock_movements VALUES (1637, 12, 35, 2, 'sale', -1, 112, 'Sale INV-20261008-0015', 'sale', 934, 1, '2026-10-08 11:56:00');
INSERT INTO public.stock_movements VALUES (1638, 1, 24, 2, 'sale', -4, 352, 'Sale INV-20261008-0015', 'sale', 934, 1, '2026-10-08 11:56:00');
INSERT INTO public.stock_movements VALUES (1639, 7, 30, 2, 'sale', -3, 235, 'Sale INV-20261008-0016', 'sale', 935, 1, '2026-10-08 12:09:00');
INSERT INTO public.stock_movements VALUES (1640, 8, 31, 2, 'sale', -1, 90, 'Sale INV-20261008-0017', 'sale', 936, 1, '2026-10-08 14:27:00');
INSERT INTO public.stock_movements VALUES (1641, 16, 39, 2, 'sale', -1, 40, 'Sale INV-20261008-0017', 'sale', 936, 1, '2026-10-08 14:27:00');
INSERT INTO public.stock_movements VALUES (1642, 9, 32, 2, 'sale', -5, 445, 'Sale INV-20261008-0017', 'sale', 936, 1, '2026-10-08 14:27:00');
INSERT INTO public.stock_movements VALUES (1643, 6, 29, 2, 'sale', -1, 129, 'Sale INV-20261008-0018', 'sale', 937, 1, '2026-10-08 15:51:00');
INSERT INTO public.stock_movements VALUES (1644, 10, 33, 2, 'sale', -2, 248, 'Sale INV-20261009-0010', 'sale', 938, 1, '2026-10-09 04:47:00');
INSERT INTO public.stock_movements VALUES (1645, 18, 40, 2, 'sale', -1, 78, 'Sale INV-20261009-0011', 'sale', 939, 1, '2026-10-09 05:49:00');
INSERT INTO public.stock_movements VALUES (1646, 9, 32, 2, 'sale', -5, 440, 'Sale INV-20261009-0011', 'sale', 939, 1, '2026-10-09 05:49:00');
INSERT INTO public.stock_movements VALUES (1647, 6, 29, 2, 'sale', -1, 128, 'Sale INV-20261009-0011', 'sale', 939, 1, '2026-10-09 05:49:00');
INSERT INTO public.stock_movements VALUES (1648, 12, 35, 2, 'sale', -1, 111, 'Sale INV-20261009-0012', 'sale', 940, 1, '2026-10-09 06:21:00');
INSERT INTO public.stock_movements VALUES (1649, 14, 37, 2, 'sale', -1, 109, 'Sale INV-20261009-0013', 'sale', 941, 1, '2026-10-09 06:28:00');
INSERT INTO public.stock_movements VALUES (1650, 1, 24, 2, 'sale', -4, 348, 'Sale INV-20261009-0014', 'sale', 942, 1, '2026-10-09 07:37:00');
INSERT INTO public.stock_movements VALUES (1651, 2, 26, 2, 'sale', -2, 238, 'Sale INV-20261009-0014', 'sale', 942, 1, '2026-10-09 07:37:00');
INSERT INTO public.stock_movements VALUES (1652, 7, 30, 2, 'sale', -3, 232, 'Sale INV-20261009-0015', 'sale', 943, 1, '2026-10-09 09:53:00');
INSERT INTO public.stock_movements VALUES (1653, 4, 27, 2, 'sale', -1, 63, 'Sale INV-20261009-0016', 'sale', 944, 1, '2026-10-09 11:27:00');
INSERT INTO public.stock_movements VALUES (1654, 16, 39, 2, 'sale', -1, 39, 'Sale INV-20261009-0017', 'sale', 945, 1, '2026-10-09 12:08:00');
INSERT INTO public.stock_movements VALUES (1655, 15, 38, 2, 'sale', -1, 72, 'Sale INV-20261009-0018', 'sale', 946, 1, '2026-10-09 13:06:00');
INSERT INTO public.stock_movements VALUES (1656, 8, 31, 2, 'sale', -1, 89, 'Sale INV-20261009-0019', 'sale', 947, 1, '2026-10-09 14:49:00');
INSERT INTO public.stock_movements VALUES (1657, 14, 37, 2, 'sale', -1, 108, 'Sale INV-20261010-0007', 'sale', 948, 1, '2026-10-10 04:04:00');
INSERT INTO public.stock_movements VALUES (1658, 2, 26, 2, 'sale', -2, 236, 'Sale INV-20261010-0008', 'sale', 949, 1, '2026-10-10 05:28:00');
INSERT INTO public.stock_movements VALUES (1659, 10, 33, 2, 'sale', -2, 246, 'Sale INV-20261010-0008', 'sale', 949, 1, '2026-10-10 05:28:00');
INSERT INTO public.stock_movements VALUES (1660, 1, 24, 2, 'sale', -3, 345, 'Sale INV-20261010-0008', 'sale', 949, 1, '2026-10-10 05:28:00');
INSERT INTO public.stock_movements VALUES (1661, 6, 29, 2, 'sale', -1, 127, 'Sale INV-20261010-0009', 'sale', 950, 1, '2026-10-10 05:52:00');
INSERT INTO public.stock_movements VALUES (1662, 9, 32, 2, 'sale', -4, 436, 'Sale INV-20261010-0010', 'sale', 951, 1, '2026-10-10 06:54:00');
INSERT INTO public.stock_movements VALUES (1663, 7, 30, 2, 'sale', -3, 229, 'Sale INV-20261010-0010', 'sale', 951, 1, '2026-10-10 06:54:00');
INSERT INTO public.stock_movements VALUES (1664, 16, 39, 2, 'sale', -1, 38, 'Sale INV-20261010-0011', 'sale', 952, 1, '2026-10-10 08:50:00');
INSERT INTO public.stock_movements VALUES (1665, 12, 35, 2, 'sale', -1, 110, 'Sale INV-20261010-0012', 'sale', 953, 1, '2026-10-10 12:26:00');
INSERT INTO public.stock_movements VALUES (1666, 4, 27, 2, 'sale', -1, 62, 'Sale INV-20261010-0013', 'sale', 954, 1, '2026-10-10 14:43:00');
INSERT INTO public.stock_movements VALUES (1667, 16, 39, 2, 'sale', -1, 37, 'Sale INV-20261011-0009', 'sale', 955, 1, '2026-10-11 06:31:00');
INSERT INTO public.stock_movements VALUES (1668, 12, 35, 2, 'sale', -1, 109, 'Sale INV-20261011-0010', 'sale', 956, 1, '2026-10-11 06:39:00');
INSERT INTO public.stock_movements VALUES (1669, 7, 30, 2, 'sale', -3, 226, 'Sale INV-20261011-0011', 'sale', 957, 1, '2026-10-11 06:44:00');
INSERT INTO public.stock_movements VALUES (1670, 6, 29, 2, 'sale', -1, 126, 'Sale INV-20261011-0011', 'sale', 957, 1, '2026-10-11 06:44:00');
INSERT INTO public.stock_movements VALUES (1671, 10, 33, 2, 'sale', -2, 244, 'Sale INV-20261011-0012', 'sale', 958, 1, '2026-10-11 06:48:00');
INSERT INTO public.stock_movements VALUES (1672, 14, 37, 2, 'sale', -1, 107, 'Sale INV-20261011-0013', 'sale', 959, 1, '2026-10-11 07:20:00');
INSERT INTO public.stock_movements VALUES (1673, 2, 26, 2, 'sale', -2, 234, 'Sale INV-20261011-0014', 'sale', 960, 1, '2026-10-11 09:08:00');
INSERT INTO public.stock_movements VALUES (1674, 20, 42, 2, 'sale', -1, 74, 'Sale INV-20261011-0014', 'sale', 960, 1, '2026-10-11 09:08:00');
INSERT INTO public.stock_movements VALUES (1675, 9, 32, 2, 'sale', -4, 432, 'Sale INV-20261011-0015', 'sale', 961, 1, '2026-10-11 14:58:00');
INSERT INTO public.stock_movements VALUES (1676, 18, 40, 2, 'sale', -1, 77, 'Sale INV-20261011-0015', 'sale', 961, 1, '2026-10-11 14:58:00');
INSERT INTO public.stock_movements VALUES (1677, 1, 24, 2, 'sale', -3, 342, 'Sale INV-20261011-0015', 'sale', 961, 1, '2026-10-11 14:58:00');
INSERT INTO public.stock_movements VALUES (1678, 2, 26, 2, 'sale', -3, 231, 'Sale INV-20261012-0009', 'sale', 962, 1, '2026-10-12 04:20:00');
INSERT INTO public.stock_movements VALUES (1679, 8, 31, 2, 'sale', -1, 88, 'Sale INV-20261012-0009', 'sale', 962, 1, '2026-10-12 04:20:00');
INSERT INTO public.stock_movements VALUES (1680, 12, 35, 2, 'sale', -2, 107, 'Sale INV-20261012-0009', 'sale', 962, 1, '2026-10-12 04:20:00');
INSERT INTO public.stock_movements VALUES (1681, 9, 32, 2, 'sale', -5, 427, 'Sale INV-20261012-0010', 'sale', 963, 1, '2026-10-12 05:48:00');
INSERT INTO public.stock_movements VALUES (1682, 15, 38, 2, 'sale', -1, 71, 'Sale INV-20261012-0010', 'sale', 963, 1, '2026-10-12 05:48:00');
INSERT INTO public.stock_movements VALUES (1683, 16, 39, 2, 'sale', -1, 36, 'Sale INV-20261012-0010', 'sale', 963, 1, '2026-10-12 05:48:00');
INSERT INTO public.stock_movements VALUES (1684, 14, 37, 2, 'sale', -1, 106, 'Sale INV-20261012-0011', 'sale', 964, 1, '2026-10-12 12:51:00');
INSERT INTO public.stock_movements VALUES (1685, 7, 30, 2, 'sale', -3, 223, 'Sale INV-20261012-0012', 'sale', 965, 1, '2026-10-12 14:43:00');
INSERT INTO public.stock_movements VALUES (1686, 4, 27, 2, 'sale', -1, 61, 'Sale INV-20261012-0012', 'sale', 965, 1, '2026-10-12 14:43:00');
INSERT INTO public.stock_movements VALUES (1687, 18, 40, 2, 'sale', -1, 76, 'Sale INV-20261012-0013', 'sale', 966, 1, '2026-10-12 14:44:00');
INSERT INTO public.stock_movements VALUES (1688, 10, 33, 2, 'sale', -3, 241, 'Sale INV-20261012-0013', 'sale', 966, 1, '2026-10-12 14:44:00');
INSERT INTO public.stock_movements VALUES (1689, 1, 24, 2, 'sale', -4, 338, 'Sale INV-20261012-0013', 'sale', 966, 1, '2026-10-12 14:44:00');
INSERT INTO public.stock_movements VALUES (1690, 6, 29, 2, 'sale', -1, 125, 'Sale INV-20261012-0014', 'sale', 967, 1, '2026-10-12 15:10:00');
INSERT INTO public.stock_movements VALUES (1691, 14, 37, 2, 'sale', -1, 105, 'Sale INV-20261013-0012', 'sale', 968, 1, '2026-10-13 05:51:00');
INSERT INTO public.stock_movements VALUES (1692, 4, 27, 2, 'sale', -1, 60, 'Sale INV-20261013-0012', 'sale', 968, 1, '2026-10-13 05:51:00');
INSERT INTO public.stock_movements VALUES (1693, 8, 31, 2, 'sale', -1, 87, 'Sale INV-20261013-0013', 'sale', 969, 1, '2026-10-13 06:29:00');
INSERT INTO public.stock_movements VALUES (1694, 2, 26, 2, 'sale', -2, 229, 'Sale INV-20261013-0014', 'sale', 970, 1, '2026-10-13 10:41:00');
INSERT INTO public.stock_movements VALUES (1695, 10, 33, 2, 'sale', -2, 239, 'Sale INV-20261013-0015', 'sale', 971, 1, '2026-10-13 11:59:00');
INSERT INTO public.stock_movements VALUES (1696, 20, 42, 2, 'sale', -1, 73, 'Sale INV-20261013-0015', 'sale', 971, 1, '2026-10-13 11:59:00');
INSERT INTO public.stock_movements VALUES (1697, 12, 35, 2, 'sale', -1, 106, 'Sale INV-20261013-0015', 'sale', 971, 1, '2026-10-13 11:59:00');
INSERT INTO public.stock_movements VALUES (1698, 9, 32, 2, 'sale', -5, 422, 'Sale INV-20261013-0016', 'sale', 972, 1, '2026-10-13 12:00:00');
INSERT INTO public.stock_movements VALUES (1699, 6, 29, 2, 'sale', -1, 124, 'Sale INV-20261013-0017', 'sale', 973, 1, '2026-10-13 14:49:00');
INSERT INTO public.stock_movements VALUES (1700, 16, 39, 2, 'sale', -1, 35, 'Sale INV-20261013-0018', 'sale', 974, 1, '2026-10-13 15:43:00');
INSERT INTO public.stock_movements VALUES (1701, 7, 30, 2, 'sale', -3, 220, 'Sale INV-20261013-0018', 'sale', 974, 1, '2026-10-13 15:43:00');
INSERT INTO public.stock_movements VALUES (1702, 1, 24, 2, 'sale', -4, 334, 'Sale INV-20261013-0018', 'sale', 974, 1, '2026-10-13 15:43:00');
INSERT INTO public.stock_movements VALUES (1703, 7, 30, 2, 'sale', -3, 217, 'Sale INV-20261014-0010', 'sale', 975, 1, '2026-10-14 07:22:00');
INSERT INTO public.stock_movements VALUES (1704, 16, 39, 2, 'sale', -1, 34, 'Sale INV-20261014-0010', 'sale', 975, 1, '2026-10-14 07:22:00');
INSERT INTO public.stock_movements VALUES (1705, 14, 37, 2, 'sale', -1, 104, 'Sale INV-20261014-0011', 'sale', 976, 1, '2026-10-14 07:33:00');
INSERT INTO public.stock_movements VALUES (1706, 9, 32, 2, 'sale', -5, 417, 'Sale INV-20261014-0012', 'sale', 977, 1, '2026-10-14 07:59:00');
INSERT INTO public.stock_movements VALUES (1707, 1, 24, 2, 'sale', -4, 330, 'Sale INV-20261014-0013', 'sale', 978, 1, '2026-10-14 07:59:00');
INSERT INTO public.stock_movements VALUES (1708, 18, 40, 2, 'sale', -1, 75, 'Sale INV-20261014-0013', 'sale', 978, 1, '2026-10-14 07:59:00');
INSERT INTO public.stock_movements VALUES (1709, 12, 35, 2, 'sale', -2, 104, 'Sale INV-20261014-0013', 'sale', 978, 1, '2026-10-14 07:59:00');
INSERT INTO public.stock_movements VALUES (1710, 4, 27, 2, 'sale', -1, 59, 'Sale INV-20261014-0014', 'sale', 979, 1, '2026-10-14 12:15:00');
INSERT INTO public.stock_movements VALUES (1711, 8, 31, 2, 'sale', -1, 86, 'Sale INV-20261014-0015', 'sale', 980, 1, '2026-10-14 12:30:00');
INSERT INTO public.stock_movements VALUES (1712, 6, 29, 2, 'sale', -2, 122, 'Sale INV-20261014-0016', 'sale', 981, 1, '2026-10-14 15:24:00');
INSERT INTO public.stock_movements VALUES (1713, 10, 33, 2, 'sale', -2, 237, 'Sale INV-20261014-0017', 'sale', 982, 1, '2026-10-14 15:27:00');
INSERT INTO public.stock_movements VALUES (1714, 2, 26, 2, 'sale', -2, 227, 'Sale INV-20261014-0017', 'sale', 982, 1, '2026-10-14 15:27:00');
INSERT INTO public.stock_movements VALUES (1715, 15, 38, 2, 'sale', -1, 70, 'Sale INV-20261014-0017', 'sale', 982, 1, '2026-10-14 15:27:00');
INSERT INTO public.stock_movements VALUES (1716, 7, 30, 2, 'sale', -3, 214, 'Sale INV-20261015-0010', 'sale', 983, 1, '2026-10-15 08:50:00');
INSERT INTO public.stock_movements VALUES (1717, 18, 40, 2, 'sale', -1, 74, 'Sale INV-20261015-0011', 'sale', 984, 1, '2026-10-15 08:56:00');
INSERT INTO public.stock_movements VALUES (1718, 4, 27, 2, 'sale', -1, 58, 'Sale INV-20261015-0012', 'sale', 985, 1, '2026-10-15 09:06:00');
INSERT INTO public.stock_movements VALUES (1719, 13, 36, 2, 'sale', -1, 13, 'Sale INV-20261015-0012', 'sale', 985, 1, '2026-10-15 09:06:00');
INSERT INTO public.stock_movements VALUES (1720, 14, 37, 2, 'sale', -1, 103, 'Sale INV-20261015-0013', 'sale', 986, 1, '2026-10-15 09:49:00');
INSERT INTO public.stock_movements VALUES (1721, 9, 32, 2, 'sale', -5, 412, 'Sale INV-20261015-0013', 'sale', 986, 1, '2026-10-15 09:49:00');
INSERT INTO public.stock_movements VALUES (1722, 10, 33, 2, 'sale', -3, 234, 'Sale INV-20261015-0014', 'sale', 987, 1, '2026-10-15 10:48:00');
INSERT INTO public.stock_movements VALUES (1723, 12, 35, 2, 'sale', -1, 103, 'Sale INV-20261015-0015', 'sale', 988, 1, '2026-10-15 10:48:00');
INSERT INTO public.stock_movements VALUES (1724, 6, 29, 2, 'sale', -1, 121, 'Sale INV-20261015-0016', 'sale', 989, 1, '2026-10-15 12:35:00');
INSERT INTO public.stock_movements VALUES (1725, 16, 39, 2, 'sale', -1, 33, 'Sale INV-20261015-0016', 'sale', 989, 1, '2026-10-15 12:35:00');
INSERT INTO public.stock_movements VALUES (1726, 2, 26, 2, 'sale', -2, 225, 'Sale INV-20261015-0017', 'sale', 990, 1, '2026-10-15 14:23:00');
INSERT INTO public.stock_movements VALUES (1727, 8, 31, 2, 'sale', -1, 85, 'Sale INV-20261015-0017', 'sale', 990, 1, '2026-10-15 14:23:00');
INSERT INTO public.stock_movements VALUES (1728, 1, 24, 2, 'sale', -4, 326, 'Sale INV-20261015-0018', 'sale', 991, 1, '2026-10-15 15:10:00');
INSERT INTO public.stock_movements VALUES (1729, 8, 31, 2, 'sale', -1, 84, 'Sale INV-20261016-0011', 'sale', 992, 1, '2026-10-16 04:09:00');
INSERT INTO public.stock_movements VALUES (1730, 12, 35, 2, 'sale', -1, 102, 'Sale INV-20261016-0012', 'sale', 993, 1, '2026-10-16 07:37:00');
INSERT INTO public.stock_movements VALUES (1731, 7, 30, 2, 'sale', -3, 211, 'Sale INV-20261016-0012', 'sale', 993, 1, '2026-10-16 07:37:00');
INSERT INTO public.stock_movements VALUES (1732, 4, 27, 2, 'sale', -1, 57, 'Sale INV-20261016-0012', 'sale', 993, 1, '2026-10-16 07:37:00');
INSERT INTO public.stock_movements VALUES (1733, 1, 24, 2, 'sale', -4, 322, 'Sale INV-20261016-0013', 'sale', 994, 1, '2026-10-16 07:43:00');
INSERT INTO public.stock_movements VALUES (1734, 18, 40, 2, 'sale', -1, 73, 'Sale INV-20261016-0014', 'sale', 995, 1, '2026-10-16 11:21:00');
INSERT INTO public.stock_movements VALUES (1735, 9, 32, 2, 'sale', -5, 407, 'Sale INV-20261016-0015', 'sale', 996, 1, '2026-10-16 12:06:00');
INSERT INTO public.stock_movements VALUES (1736, 10, 33, 2, 'sale', -3, 231, 'Sale INV-20261016-0016', 'sale', 997, 1, '2026-10-16 12:29:00');
INSERT INTO public.stock_movements VALUES (1737, 15, 38, 2, 'sale', -1, 69, 'Sale INV-20261016-0017', 'sale', 998, 1, '2026-10-16 13:42:00');
INSERT INTO public.stock_movements VALUES (1738, 16, 39, 2, 'sale', -1, 32, 'Sale INV-20261016-0018', 'sale', 999, 1, '2026-10-16 13:49:00');
INSERT INTO public.stock_movements VALUES (1739, 6, 29, 2, 'sale', -1, 120, 'Sale INV-20261016-0018', 'sale', 999, 1, '2026-10-16 13:49:00');
INSERT INTO public.stock_movements VALUES (1740, 2, 26, 2, 'sale', -2, 223, 'Sale INV-20261016-0018', 'sale', 999, 1, '2026-10-16 13:49:00');
INSERT INTO public.stock_movements VALUES (1741, 14, 37, 2, 'sale', -1, 102, 'Sale INV-20261016-0019', 'sale', 1000, 1, '2026-10-16 15:36:00');
INSERT INTO public.stock_movements VALUES (1742, 10, 33, 2, 'sale', -2, 229, 'Sale INV-20261017-0010', 'sale', 1001, 1, '2026-10-17 05:02:00');
INSERT INTO public.stock_movements VALUES (1743, 2, 26, 2, 'sale', -2, 221, 'Sale INV-20261017-0010', 'sale', 1001, 1, '2026-10-17 05:02:00');
INSERT INTO public.stock_movements VALUES (1744, 7, 30, 2, 'sale', -3, 208, 'Sale INV-20261017-0011', 'sale', 1002, 1, '2026-10-17 06:28:00');
INSERT INTO public.stock_movements VALUES (1745, 8, 31, 2, 'sale', -1, 83, 'Sale INV-20261017-0012', 'sale', 1003, 1, '2026-10-17 08:38:00');
INSERT INTO public.stock_movements VALUES (1746, 12, 35, 2, 'sale', -1, 101, 'Sale INV-20261017-0012', 'sale', 1003, 1, '2026-10-17 08:38:00');
INSERT INTO public.stock_movements VALUES (1747, 6, 29, 2, 'sale', -1, 119, 'Sale INV-20261017-0012', 'sale', 1003, 1, '2026-10-17 08:38:00');
INSERT INTO public.stock_movements VALUES (1748, 9, 32, 2, 'sale', -4, 403, 'Sale INV-20261017-0013', 'sale', 1004, 1, '2026-10-17 10:16:00');
INSERT INTO public.stock_movements VALUES (1749, 1, 24, 2, 'sale', -3, 319, 'Sale INV-20261017-0013', 'sale', 1004, 1, '2026-10-17 10:16:00');
INSERT INTO public.stock_movements VALUES (1750, 18, 40, 2, 'sale', -1, 72, 'Sale INV-20261017-0014', 'sale', 1005, 1, '2026-10-17 14:20:00');
INSERT INTO public.stock_movements VALUES (1751, 20, 42, 2, 'sale', -1, 72, 'Sale INV-20261017-0014', 'sale', 1005, 1, '2026-10-17 14:20:00');
INSERT INTO public.stock_movements VALUES (1752, 16, 39, 2, 'sale', -1, 31, 'Sale INV-20261017-0015', 'sale', 1006, 1, '2026-10-17 14:44:00');
INSERT INTO public.stock_movements VALUES (1753, 1, 24, 2, 'sale', -3, 316, 'Sale INV-20261018-0008', 'sale', 1007, 1, '2026-10-18 05:34:00');
INSERT INTO public.stock_movements VALUES (1754, 14, 37, 2, 'sale', -1, 101, 'Sale INV-20261018-0009', 'sale', 1008, 1, '2026-10-18 07:58:00');
INSERT INTO public.stock_movements VALUES (1755, 6, 29, 2, 'sale', -1, 118, 'Sale INV-20261018-0010', 'sale', 1009, 1, '2026-10-18 08:20:00');
INSERT INTO public.stock_movements VALUES (1756, 12, 35, 2, 'sale', -1, 100, 'Sale INV-20261018-0011', 'sale', 1010, 1, '2026-10-18 09:16:00');
INSERT INTO public.stock_movements VALUES (1757, 2, 26, 2, 'sale', -2, 219, 'Sale INV-20261018-0012', 'sale', 1011, 1, '2026-10-18 10:30:00');
INSERT INTO public.stock_movements VALUES (1758, 16, 39, 2, 'sale', -1, 30, 'Sale INV-20261018-0012', 'sale', 1011, 1, '2026-10-18 10:30:00');
INSERT INTO public.stock_movements VALUES (1759, 8, 31, 2, 'sale', -1, 82, 'Sale INV-20261018-0012', 'sale', 1011, 1, '2026-10-18 10:30:00');
INSERT INTO public.stock_movements VALUES (1760, 18, 40, 2, 'sale', -1, 71, 'Sale INV-20261018-0013', 'sale', 1012, 1, '2026-10-18 10:52:00');
INSERT INTO public.stock_movements VALUES (1761, 4, 27, 2, 'sale', -1, 56, 'Sale INV-20261018-0014', 'sale', 1013, 1, '2026-10-18 12:08:00');
INSERT INTO public.stock_movements VALUES (1762, 7, 30, 2, 'sale', -3, 205, 'Sale INV-20261018-0014', 'sale', 1013, 1, '2026-10-18 12:08:00');
INSERT INTO public.stock_movements VALUES (1763, 10, 33, 2, 'sale', -2, 227, 'Sale INV-20261018-0015', 'sale', 1014, 1, '2026-10-18 13:13:00');
INSERT INTO public.stock_movements VALUES (1764, 9, 32, 2, 'sale', -4, 399, 'Sale INV-20261018-0015', 'sale', 1014, 1, '2026-10-18 13:13:00');
INSERT INTO public.stock_movements VALUES (1765, 15, 38, 2, 'sale', -1, 68, 'Sale INV-20261018-0015', 'sale', 1014, 1, '2026-10-18 13:13:00');
INSERT INTO public.stock_movements VALUES (1766, 12, 35, 2, 'sale', -1, 99, 'Sale INV-20261019-0009', 'sale', 1015, 1, '2026-10-19 04:35:00');
INSERT INTO public.stock_movements VALUES (1767, 7, 30, 2, 'sale', -3, 202, 'Sale INV-20261019-0010', 'sale', 1016, 1, '2026-10-19 04:48:00');
INSERT INTO public.stock_movements VALUES (1768, 6, 29, 2, 'sale', -2, 116, 'Sale INV-20261019-0011', 'sale', 1017, 1, '2026-10-19 04:57:00');
INSERT INTO public.stock_movements VALUES (1769, 14, 37, 2, 'sale', -1, 100, 'Sale INV-20261019-0011', 'sale', 1017, 1, '2026-10-19 04:57:00');
INSERT INTO public.stock_movements VALUES (1770, 10, 33, 2, 'sale', -2, 225, 'Sale INV-20261019-0012', 'sale', 1018, 1, '2026-10-19 05:05:00');
INSERT INTO public.stock_movements VALUES (1771, 8, 31, 2, 'sale', -1, 81, 'Sale INV-20261019-0012', 'sale', 1018, 1, '2026-10-19 05:05:00');
INSERT INTO public.stock_movements VALUES (1772, 20, 42, 2, 'sale', -1, 71, 'Sale INV-20261019-0012', 'sale', 1018, 1, '2026-10-19 05:05:00');
INSERT INTO public.stock_movements VALUES (1773, 18, 40, 2, 'sale', -1, 70, 'Sale INV-20261019-0013', 'sale', 1019, 1, '2026-10-19 05:32:00');
INSERT INTO public.stock_movements VALUES (1774, 4, 27, 2, 'sale', -1, 55, 'Sale INV-20261019-0014', 'sale', 1020, 1, '2026-10-19 07:25:00');
INSERT INTO public.stock_movements VALUES (1775, 1, 24, 2, 'sale', -4, 312, 'Sale INV-20261019-0014', 'sale', 1020, 1, '2026-10-19 07:25:00');
INSERT INTO public.stock_movements VALUES (1776, 15, 38, 2, 'sale', -1, 67, 'Sale INV-20261019-0015', 'sale', 1021, 1, '2026-10-19 08:22:00');
INSERT INTO public.stock_movements VALUES (1777, 9, 32, 2, 'sale', -5, 394, 'Sale INV-20261019-0016', 'sale', 1022, 1, '2026-10-19 10:19:00');
INSERT INTO public.stock_movements VALUES (1778, 2, 26, 2, 'sale', -2, 217, 'Sale INV-20261019-0017', 'sale', 1023, 1, '2026-10-19 15:25:00');
INSERT INTO public.stock_movements VALUES (1779, 4, 27, 2, 'sale', -1, 54, 'Sale INV-20261020-0012', 'sale', 1024, 1, '2026-10-20 05:56:00');
INSERT INTO public.stock_movements VALUES (1780, 1, 24, 2, 'sale', -4, 308, 'Sale INV-20261020-0012', 'sale', 1024, 1, '2026-10-20 05:56:00');
INSERT INTO public.stock_movements VALUES (1781, 6, 29, 2, 'sale', -1, 115, 'Sale INV-20261020-0012', 'sale', 1024, 1, '2026-10-20 05:56:00');
INSERT INTO public.stock_movements VALUES (1782, 7, 30, 2, 'sale', -3, 199, 'Sale INV-20261020-0013', 'sale', 1025, 1, '2026-10-20 05:58:00');
INSERT INTO public.stock_movements VALUES (1783, 9, 32, 2, 'sale', -5, 389, 'Sale INV-20261020-0013', 'sale', 1025, 1, '2026-10-20 05:58:00');
INSERT INTO public.stock_movements VALUES (1784, 20, 42, 2, 'sale', -1, 70, 'Sale INV-20261020-0013', 'sale', 1025, 1, '2026-10-20 05:58:00');
INSERT INTO public.stock_movements VALUES (1785, 12, 35, 2, 'sale', -2, 97, 'Sale INV-20261020-0014', 'sale', 1026, 1, '2026-10-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1786, 10, 33, 2, 'sale', -3, 222, 'Sale INV-20261020-0014', 'sale', 1026, 1, '2026-10-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1787, 8, 31, 2, 'sale', -1, 80, 'Sale INV-20261020-0014', 'sale', 1026, 1, '2026-10-20 06:32:00');
INSERT INTO public.stock_movements VALUES (1788, 14, 37, 2, 'sale', -1, 99, 'Sale INV-20261020-0015', 'sale', 1027, 1, '2026-10-20 07:04:00');
INSERT INTO public.stock_movements VALUES (1789, 18, 40, 2, 'sale', -1, 69, 'Sale INV-20261020-0016', 'sale', 1028, 1, '2026-10-20 08:26:00');
INSERT INTO public.stock_movements VALUES (1790, 2, 26, 2, 'sale', -2, 215, 'Sale INV-20261020-0017', 'sale', 1029, 1, '2026-10-20 08:37:00');
INSERT INTO public.stock_movements VALUES (1791, 15, 38, 2, 'sale', -1, 66, 'Sale INV-20261020-0018', 'sale', 1030, 1, '2026-10-20 11:43:00');
INSERT INTO public.stock_movements VALUES (1792, 16, 39, 2, 'sale', -1, 29, 'Sale INV-20261020-0019', 'sale', 1031, 1, '2026-10-20 13:33:00');
INSERT INTO public.stock_movements VALUES (1793, 7, 30, 2, 'sale', -3, 196, 'Sale INV-20261021-0009', 'sale', 1032, 1, '2026-10-21 04:56:00');
INSERT INTO public.stock_movements VALUES (1794, 18, 40, 2, 'sale', -1, 68, 'Sale INV-20261021-0009', 'sale', 1032, 1, '2026-10-21 04:56:00');
INSERT INTO public.stock_movements VALUES (1795, 1, 24, 2, 'sale', -4, 304, 'Sale INV-20261021-0009', 'sale', 1032, 1, '2026-10-21 04:56:00');
INSERT INTO public.stock_movements VALUES (1796, 10, 33, 2, 'sale', -3, 219, 'Sale INV-20261021-0010', 'sale', 1033, 1, '2026-10-21 05:32:00');
INSERT INTO public.stock_movements VALUES (1797, 4, 27, 2, 'sale', -1, 53, 'Sale INV-20261021-0010', 'sale', 1033, 1, '2026-10-21 05:32:00');
INSERT INTO public.stock_movements VALUES (1798, 12, 35, 2, 'sale', -2, 95, 'Sale INV-20261021-0010', 'sale', 1033, 1, '2026-10-21 05:32:00');
INSERT INTO public.stock_movements VALUES (1799, 9, 32, 2, 'sale', -5, 384, 'Sale INV-20261021-0011', 'sale', 1034, 1, '2026-10-21 06:59:00');
INSERT INTO public.stock_movements VALUES (1800, 14, 37, 2, 'sale', -1, 98, 'Sale INV-20261021-0012', 'sale', 1035, 1, '2026-10-21 08:40:00');
INSERT INTO public.stock_movements VALUES (1801, 6, 29, 2, 'sale', -2, 113, 'Sale INV-20261021-0012', 'sale', 1035, 1, '2026-10-21 08:40:00');
INSERT INTO public.stock_movements VALUES (1802, 16, 39, 2, 'sale', -1, 28, 'Sale INV-20261021-0012', 'sale', 1035, 1, '2026-10-21 08:40:00');
INSERT INTO public.stock_movements VALUES (1803, 8, 31, 2, 'sale', -1, 79, 'Sale INV-20261021-0013', 'sale', 1036, 1, '2026-10-21 13:45:00');
INSERT INTO public.stock_movements VALUES (1804, 15, 38, 2, 'sale', -1, 65, 'Sale INV-20261021-0013', 'sale', 1036, 1, '2026-10-21 13:45:00');
INSERT INTO public.stock_movements VALUES (1805, 2, 26, 2, 'sale', -2, 213, 'Sale INV-20261021-0014', 'sale', 1037, 1, '2026-10-21 13:56:00');
INSERT INTO public.stock_movements VALUES (1806, 10, 33, 2, 'sale', -2, 217, 'Sale INV-20261022-0011', 'sale', 1038, 1, '2026-10-22 04:18:00');
INSERT INTO public.stock_movements VALUES (1807, 6, 29, 2, 'sale', -1, 112, 'Sale INV-20261022-0011', 'sale', 1038, 1, '2026-10-22 04:18:00');
INSERT INTO public.stock_movements VALUES (1808, 4, 27, 2, 'sale', -1, 52, 'Sale INV-20261022-0012', 'sale', 1039, 1, '2026-10-22 04:19:00');
INSERT INTO public.stock_movements VALUES (1809, 2, 26, 2, 'sale', -3, 210, 'Sale INV-20261022-0013', 'sale', 1040, 1, '2026-10-22 04:21:00');
INSERT INTO public.stock_movements VALUES (1810, 16, 39, 2, 'sale', -1, 27, 'Sale INV-20261022-0014', 'sale', 1041, 1, '2026-10-22 04:46:00');
INSERT INTO public.stock_movements VALUES (1811, 7, 30, 2, 'sale', -3, 193, 'Sale INV-20261022-0015', 'sale', 1042, 1, '2026-10-22 05:52:00');
INSERT INTO public.stock_movements VALUES (1812, 1, 24, 2, 'sale', -4, 300, 'Sale INV-20261022-0015', 'sale', 1042, 1, '2026-10-22 05:52:00');
INSERT INTO public.stock_movements VALUES (1813, 9, 32, 2, 'sale', -5, 379, 'Sale INV-20261022-0016', 'sale', 1043, 1, '2026-10-22 06:48:00');
INSERT INTO public.stock_movements VALUES (1814, 8, 31, 2, 'sale', -1, 78, 'Sale INV-20261022-0016', 'sale', 1043, 1, '2026-10-22 06:48:00');
INSERT INTO public.stock_movements VALUES (1815, 18, 40, 2, 'sale', -1, 67, 'Sale INV-20261022-0017', 'sale', 1044, 1, '2026-10-22 06:51:00');
INSERT INTO public.stock_movements VALUES (1816, 14, 37, 2, 'sale', -1, 97, 'Sale INV-20261022-0018', 'sale', 1045, 1, '2026-10-22 07:52:00');
INSERT INTO public.stock_movements VALUES (1817, 12, 35, 2, 'sale', -2, 93, 'Sale INV-20261022-0019', 'sale', 1046, 1, '2026-10-22 15:59:00');
INSERT INTO public.stock_movements VALUES (1818, 1, 24, 2, 'sale', -4, 296, 'Sale INV-20261023-0012', 'sale', 1047, 1, '2026-10-23 04:35:00');
INSERT INTO public.stock_movements VALUES (1819, 9, 32, 2, 'sale', -5, 374, 'Sale INV-20261023-0013', 'sale', 1048, 1, '2026-10-23 07:25:00');
INSERT INTO public.stock_movements VALUES (1820, 12, 35, 2, 'sale', -1, 92, 'Sale INV-20261023-0013', 'sale', 1048, 1, '2026-10-23 07:25:00');
INSERT INTO public.stock_movements VALUES (1821, 10, 33, 2, 'sale', -3, 214, 'Sale INV-20261023-0013', 'sale', 1048, 1, '2026-10-23 07:25:00');
INSERT INTO public.stock_movements VALUES (1822, 7, 30, 2, 'sale', -3, 190, 'Sale INV-20261023-0014', 'sale', 1049, 1, '2026-10-23 10:13:00');
INSERT INTO public.stock_movements VALUES (1823, 2, 26, 2, 'sale', -3, 207, 'Sale INV-20261023-0015', 'sale', 1050, 1, '2026-10-23 10:46:00');
INSERT INTO public.stock_movements VALUES (1824, 8, 31, 2, 'sale', -1, 77, 'Sale INV-20261023-0015', 'sale', 1050, 1, '2026-10-23 10:46:00');
INSERT INTO public.stock_movements VALUES (1825, 6, 29, 2, 'sale', -1, 111, 'Sale INV-20261023-0015', 'sale', 1050, 1, '2026-10-23 10:46:00');
INSERT INTO public.stock_movements VALUES (1826, 14, 37, 2, 'sale', -1, 96, 'Sale INV-20261023-0016', 'sale', 1051, 1, '2026-10-23 14:43:00');
INSERT INTO public.stock_movements VALUES (1827, 20, 42, 2, 'sale', -1, 69, 'Sale INV-20261024-0009', 'sale', 1052, 1, '2026-10-24 04:12:00');
INSERT INTO public.stock_movements VALUES (1828, 18, 40, 2, 'sale', -1, 66, 'Sale INV-20261024-0009', 'sale', 1052, 1, '2026-10-24 04:12:00');
INSERT INTO public.stock_movements VALUES (1829, 15, 38, 2, 'sale', -1, 64, 'Sale INV-20261024-0009', 'sale', 1052, 1, '2026-10-24 04:12:00');
INSERT INTO public.stock_movements VALUES (1830, 6, 29, 2, 'sale', -1, 110, 'Sale INV-20261024-0010', 'sale', 1053, 1, '2026-10-24 07:26:00');
INSERT INTO public.stock_movements VALUES (1831, 10, 33, 2, 'sale', -2, 212, 'Sale INV-20261024-0010', 'sale', 1053, 1, '2026-10-24 07:26:00');
INSERT INTO public.stock_movements VALUES (1832, 14, 37, 2, 'sale', -1, 95, 'Sale INV-20261024-0010', 'sale', 1053, 1, '2026-10-24 07:26:00');
INSERT INTO public.stock_movements VALUES (1833, 7, 30, 2, 'sale', -3, 187, 'Sale INV-20261024-0011', 'sale', 1054, 1, '2026-10-24 09:02:00');
INSERT INTO public.stock_movements VALUES (1834, 9, 32, 2, 'sale', -4, 370, 'Sale INV-20261024-0012', 'sale', 1055, 1, '2026-10-24 09:31:00');
INSERT INTO public.stock_movements VALUES (1835, 8, 31, 2, 'sale', -1, 76, 'Sale INV-20261024-0013', 'sale', 1056, 1, '2026-10-24 09:41:00');
INSERT INTO public.stock_movements VALUES (1836, 12, 35, 2, 'sale', -1, 91, 'Sale INV-20261024-0014', 'sale', 1057, 1, '2026-10-24 11:30:00');
INSERT INTO public.stock_movements VALUES (1837, 2, 26, 2, 'sale', -2, 205, 'Sale INV-20261024-0014', 'sale', 1057, 1, '2026-10-24 11:30:00');
INSERT INTO public.stock_movements VALUES (1838, 4, 27, 2, 'sale', -1, 51, 'Sale INV-20261024-0015', 'sale', 1058, 1, '2026-10-24 14:20:00');
INSERT INTO public.stock_movements VALUES (1839, 16, 39, 2, 'sale', -1, 26, 'Sale INV-20261024-0016', 'sale', 1059, 1, '2026-10-24 14:27:00');
INSERT INTO public.stock_movements VALUES (1840, 1, 24, 2, 'sale', -3, 293, 'Sale INV-20261024-0016', 'sale', 1059, 1, '2026-10-24 14:27:00');
INSERT INTO public.stock_movements VALUES (1841, 1, 24, 2, 'sale', -3, 290, 'Sale INV-20261025-0009', 'sale', 1060, 1, '2026-10-25 08:54:00');
INSERT INTO public.stock_movements VALUES (1842, 12, 35, 2, 'sale', -1, 90, 'Sale INV-20261025-0009', 'sale', 1060, 1, '2026-10-25 08:54:00');
INSERT INTO public.stock_movements VALUES (1843, 10, 33, 2, 'sale', -2, 210, 'Sale INV-20261025-0009', 'sale', 1060, 1, '2026-10-25 08:54:00');
INSERT INTO public.stock_movements VALUES (1844, 2, 26, 2, 'sale', -2, 203, 'Sale INV-20261025-0010', 'sale', 1061, 1, '2026-10-25 10:47:00');
INSERT INTO public.stock_movements VALUES (1845, 8, 31, 2, 'sale', -1, 75, 'Sale INV-20261025-0010', 'sale', 1061, 1, '2026-10-25 10:47:00');
INSERT INTO public.stock_movements VALUES (1846, 14, 37, 2, 'sale', -1, 94, 'Sale INV-20261025-0010', 'sale', 1061, 1, '2026-10-25 10:47:00');
INSERT INTO public.stock_movements VALUES (1847, 7, 30, 2, 'sale', -3, 184, 'Sale INV-20261025-0011', 'sale', 1062, 1, '2026-10-25 14:36:00');
INSERT INTO public.stock_movements VALUES (1848, 9, 32, 2, 'sale', -4, 366, 'Sale INV-20261025-0011', 'sale', 1062, 1, '2026-10-25 14:36:00');
INSERT INTO public.stock_movements VALUES (1849, 6, 29, 2, 'sale', -1, 109, 'Sale INV-20261025-0012', 'sale', 1063, 1, '2026-10-25 15:03:00');
INSERT INTO public.stock_movements VALUES (1850, 6, 29, 2, 'sale', -1, 108, 'Sale INV-20261026-0009', 'sale', 1064, 1, '2026-10-26 04:10:00');
INSERT INTO public.stock_movements VALUES (1851, 9, 32, 2, 'sale', -5, 361, 'Sale INV-20261026-0009', 'sale', 1064, 1, '2026-10-26 04:10:00');
INSERT INTO public.stock_movements VALUES (1852, 12, 35, 2, 'sale', -1, 89, 'Sale INV-20261026-0009', 'sale', 1064, 1, '2026-10-26 04:10:00');
INSERT INTO public.stock_movements VALUES (1853, 16, 39, 2, 'sale', -1, 25, 'Sale INV-20261026-0010', 'sale', 1065, 1, '2026-10-26 07:12:00');
INSERT INTO public.stock_movements VALUES (1854, 4, 27, 2, 'sale', -1, 50, 'Sale INV-20261026-0011', 'sale', 1066, 1, '2026-10-26 10:23:00');
INSERT INTO public.stock_movements VALUES (1855, 10, 33, 2, 'sale', -3, 207, 'Sale INV-20261026-0011', 'sale', 1066, 1, '2026-10-26 10:23:00');
INSERT INTO public.stock_movements VALUES (1856, 7, 30, 2, 'sale', -3, 181, 'Sale INV-20261026-0011', 'sale', 1066, 1, '2026-10-26 10:23:00');
INSERT INTO public.stock_movements VALUES (1857, 14, 37, 2, 'sale', -1, 93, 'Sale INV-20261026-0012', 'sale', 1067, 1, '2026-10-26 11:55:00');
INSERT INTO public.stock_movements VALUES (1858, 2, 26, 2, 'sale', -3, 200, 'Sale INV-20261026-0012', 'sale', 1067, 1, '2026-10-26 11:55:00');
INSERT INTO public.stock_movements VALUES (1859, 8, 31, 2, 'sale', -1, 74, 'Sale INV-20261026-0012', 'sale', 1067, 1, '2026-10-26 11:55:00');
INSERT INTO public.stock_movements VALUES (1860, 18, 40, 2, 'sale', -1, 65, 'Sale INV-20261026-0013', 'sale', 1068, 1, '2026-10-26 15:48:00');
INSERT INTO public.stock_movements VALUES (1861, 1, 24, 2, 'sale', -4, 286, 'Sale INV-20261026-0013', 'sale', 1068, 1, '2026-10-26 15:48:00');
INSERT INTO public.stock_movements VALUES (1862, 1, 24, 2, 'sale', -4, 282, 'Sale INV-20261027-0010', 'sale', 1069, 1, '2026-10-27 05:03:00');
INSERT INTO public.stock_movements VALUES (1863, 4, 27, 2, 'sale', -1, 49, 'Sale INV-20261027-0010', 'sale', 1069, 1, '2026-10-27 05:03:00');
INSERT INTO public.stock_movements VALUES (1864, 9, 32, 2, 'sale', -5, 356, 'Sale INV-20261027-0010', 'sale', 1069, 1, '2026-10-27 05:03:00');
INSERT INTO public.stock_movements VALUES (1865, 6, 29, 2, 'sale', -2, 106, 'Sale INV-20261027-0011', 'sale', 1070, 1, '2026-10-27 06:27:00');
INSERT INTO public.stock_movements VALUES (1866, 2, 26, 2, 'sale', -3, 197, 'Sale INV-20261027-0012', 'sale', 1071, 1, '2026-10-27 06:54:00');
INSERT INTO public.stock_movements VALUES (1867, 8, 31, 2, 'sale', -1, 73, 'Sale INV-20261027-0013', 'sale', 1072, 1, '2026-10-27 12:50:00');
INSERT INTO public.stock_movements VALUES (1868, 20, 42, 2, 'sale', -1, 68, 'Sale INV-20261027-0014', 'sale', 1073, 1, '2026-10-27 13:26:00');
INSERT INTO public.stock_movements VALUES (1869, 14, 37, 2, 'sale', -1, 92, 'Sale INV-20261027-0014', 'sale', 1073, 1, '2026-10-27 13:26:00');
INSERT INTO public.stock_movements VALUES (1870, 10, 33, 2, 'sale', -3, 204, 'Sale INV-20261027-0014', 'sale', 1073, 1, '2026-10-27 13:26:00');
INSERT INTO public.stock_movements VALUES (1871, 7, 30, 2, 'sale', -3, 178, 'Sale INV-20261027-0015', 'sale', 1074, 1, '2026-10-27 13:48:00');
INSERT INTO public.stock_movements VALUES (1872, 18, 40, 2, 'sale', -1, 64, 'Sale INV-20261027-0016', 'sale', 1075, 1, '2026-10-27 14:00:00');
INSERT INTO public.stock_movements VALUES (1873, 12, 35, 2, 'sale', -1, 88, 'Sale INV-20261027-0017', 'sale', 1076, 1, '2026-10-27 15:47:00');
INSERT INTO public.stock_movements VALUES (1874, 16, 39, 2, 'sale', -1, 24, 'Sale INV-20261027-0017', 'sale', 1076, 1, '2026-10-27 15:47:00');
INSERT INTO public.stock_movements VALUES (1875, 8, 31, 2, 'sale', -1, 72, 'Sale INV-20261028-0010', 'sale', 1077, 1, '2026-10-28 05:29:00');
INSERT INTO public.stock_movements VALUES (1876, 7, 30, 2, 'sale', -3, 175, 'Sale INV-20261028-0011', 'sale', 1078, 1, '2026-10-28 08:57:00');
INSERT INTO public.stock_movements VALUES (1877, 14, 37, 2, 'sale', -1, 91, 'Sale INV-20261028-0012', 'sale', 1079, 1, '2026-10-28 09:16:00');
INSERT INTO public.stock_movements VALUES (1878, 2, 26, 2, 'sale', -2, 195, 'Sale INV-20261028-0012', 'sale', 1079, 1, '2026-10-28 09:16:00');
INSERT INTO public.stock_movements VALUES (1879, 10, 33, 2, 'sale', -3, 201, 'Sale INV-20261028-0012', 'sale', 1079, 1, '2026-10-28 09:16:00');
INSERT INTO public.stock_movements VALUES (1880, 16, 39, 2, 'sale', -1, 23, 'Sale INV-20261028-0013', 'sale', 1080, 1, '2026-10-28 09:43:00');
INSERT INTO public.stock_movements VALUES (1881, 12, 35, 2, 'sale', -1, 87, 'Sale INV-20261028-0013', 'sale', 1080, 1, '2026-10-28 09:43:00');
INSERT INTO public.stock_movements VALUES (1882, 1, 24, 2, 'sale', -4, 278, 'Sale INV-20261028-0013', 'sale', 1080, 1, '2026-10-28 09:43:00');
INSERT INTO public.stock_movements VALUES (1883, 6, 29, 2, 'sale', -1, 105, 'Sale INV-20261028-0014', 'sale', 1081, 1, '2026-10-28 09:52:00');
INSERT INTO public.stock_movements VALUES (1884, 9, 32, 2, 'sale', -5, 351, 'Sale INV-20261028-0015', 'sale', 1082, 1, '2026-10-28 09:59:00');
INSERT INTO public.stock_movements VALUES (1885, 20, 42, 2, 'sale', -1, 67, 'Sale INV-20261028-0015', 'sale', 1082, 1, '2026-10-28 09:59:00');
INSERT INTO public.stock_movements VALUES (1886, 15, 38, 2, 'sale', -1, 63, 'Sale INV-20261028-0015', 'sale', 1082, 1, '2026-10-28 09:59:00');
INSERT INTO public.stock_movements VALUES (1887, 18, 40, 2, 'sale', -1, 63, 'Sale INV-20261028-0016', 'sale', 1083, 1, '2026-10-28 15:33:00');
INSERT INTO public.stock_movements VALUES (1888, 18, 40, 2, 'sale', -1, 62, 'Sale INV-20261029-0010', 'sale', 1084, 1, '2026-10-29 04:15:00');
INSERT INTO public.stock_movements VALUES (1889, 2, 26, 2, 'sale', -2, 193, 'Sale INV-20261029-0010', 'sale', 1084, 1, '2026-10-29 04:15:00');
INSERT INTO public.stock_movements VALUES (1890, 7, 30, 2, 'sale', -3, 172, 'Sale INV-20261029-0011', 'sale', 1085, 1, '2026-10-29 05:30:00');
INSERT INTO public.stock_movements VALUES (1891, 6, 29, 2, 'sale', -2, 103, 'Sale INV-20261029-0011', 'sale', 1085, 1, '2026-10-29 05:30:00');
INSERT INTO public.stock_movements VALUES (1892, 8, 31, 2, 'sale', -1, 71, 'Sale INV-20261029-0012', 'sale', 1086, 1, '2026-10-29 06:05:00');
INSERT INTO public.stock_movements VALUES (1893, 14, 37, 2, 'sale', -1, 90, 'Sale INV-20261029-0013', 'sale', 1087, 1, '2026-10-29 08:49:00');
INSERT INTO public.stock_movements VALUES (1894, 16, 39, 2, 'sale', -1, 22, 'Sale INV-20261029-0014', 'sale', 1088, 1, '2026-10-29 09:28:00');
INSERT INTO public.stock_movements VALUES (1895, 4, 27, 2, 'sale', -1, 48, 'Sale INV-20261029-0015', 'sale', 1089, 1, '2026-10-29 10:34:00');
INSERT INTO public.stock_movements VALUES (1896, 9, 32, 2, 'sale', -5, 346, 'Sale INV-20261029-0015', 'sale', 1089, 1, '2026-10-29 10:34:00');
INSERT INTO public.stock_movements VALUES (1897, 12, 35, 2, 'sale', -1, 86, 'Sale INV-20261029-0016', 'sale', 1090, 1, '2026-10-29 12:32:00');
INSERT INTO public.stock_movements VALUES (1898, 10, 33, 2, 'sale', -2, 199, 'Sale INV-20261029-0016', 'sale', 1090, 1, '2026-10-29 12:32:00');
INSERT INTO public.stock_movements VALUES (1899, 1, 24, 2, 'sale', -4, 274, 'Sale INV-20261029-0017', 'sale', 1091, 1, '2026-10-29 13:07:00');
INSERT INTO public.stock_movements VALUES (1900, 15, 38, 2, 'sale', -1, 62, 'Sale INV-20261029-0017', 'sale', 1091, 1, '2026-10-29 13:07:00');
INSERT INTO public.stock_movements VALUES (1901, 20, 42, 2, 'sale', -1, 66, 'Sale INV-20261030-0009', 'sale', 1092, 1, '2026-10-30 08:10:00');
INSERT INTO public.stock_movements VALUES (1902, 8, 31, 2, 'sale', -1, 70, 'Sale INV-20261030-0010', 'sale', 1093, 1, '2026-10-30 09:53:00');
INSERT INTO public.stock_movements VALUES (1903, 10, 33, 2, 'sale', -2, 197, 'Sale INV-20261030-0011', 'sale', 1094, 1, '2026-10-30 11:21:00');
INSERT INTO public.stock_movements VALUES (1904, 7, 30, 2, 'sale', -3, 169, 'Sale INV-20261030-0012', 'sale', 1095, 1, '2026-10-30 13:25:00');
INSERT INTO public.stock_movements VALUES (1905, 9, 32, 2, 'sale', -5, 341, 'Sale INV-20261030-0013', 'sale', 1096, 1, '2026-10-30 13:43:00');
INSERT INTO public.stock_movements VALUES (1906, 6, 29, 2, 'sale', -2, 101, 'Sale INV-20261030-0014', 'sale', 1097, 1, '2026-10-30 14:30:00');
INSERT INTO public.stock_movements VALUES (1907, 2, 26, 2, 'sale', -2, 191, 'Sale INV-20261030-0014', 'sale', 1097, 1, '2026-10-30 14:30:00');
INSERT INTO public.stock_movements VALUES (1908, 18, 40, 2, 'sale', -1, 61, 'Sale INV-20261030-0014', 'sale', 1097, 1, '2026-10-30 14:30:00');
INSERT INTO public.stock_movements VALUES (1909, 16, 39, 2, 'sale', -1, 21, 'Sale INV-20261030-0015', 'sale', 1098, 1, '2026-10-30 15:11:00');
INSERT INTO public.stock_movements VALUES (1910, 1, 24, 2, 'sale', -4, 270, 'Sale INV-20261030-0016', 'sale', 1099, 1, '2026-10-30 15:26:00');
INSERT INTO public.stock_movements VALUES (1911, 12, 35, 2, 'sale', -1, 85, 'Sale INV-20261030-0016', 'sale', 1099, 1, '2026-10-30 15:26:00');
INSERT INTO public.stock_movements VALUES (1912, 14, 37, 2, 'sale', -1, 89, 'Sale INV-20261030-0016', 'sale', 1099, 1, '2026-10-30 15:26:00');
INSERT INTO public.stock_movements VALUES (1913, 12, 35, 2, 'sale', -1, 84, 'Sale INV-20261031-0008', 'sale', 1100, 1, '2026-10-31 05:00:00');
INSERT INTO public.stock_movements VALUES (1914, 10, 33, 2, 'sale', -2, 195, 'Sale INV-20261031-0009', 'sale', 1101, 1, '2026-10-31 06:16:00');
INSERT INTO public.stock_movements VALUES (1915, 2, 26, 2, 'sale', -2, 189, 'Sale INV-20261031-0009', 'sale', 1101, 1, '2026-10-31 06:16:00');
INSERT INTO public.stock_movements VALUES (1916, 7, 30, 2, 'sale', -2, 167, 'Sale INV-20261031-0009', 'sale', 1101, 1, '2026-10-31 06:16:00');
INSERT INTO public.stock_movements VALUES (1917, 1, 24, 2, 'sale', -3, 267, 'Sale INV-20261031-0010', 'sale', 1102, 1, '2026-10-31 06:25:00');
INSERT INTO public.stock_movements VALUES (1918, 6, 29, 2, 'sale', -1, 100, 'Sale INV-20261031-0011', 'sale', 1103, 1, '2026-10-31 13:21:00');
INSERT INTO public.stock_movements VALUES (1919, 14, 37, 2, 'sale', -1, 88, 'Sale INV-20261031-0012', 'sale', 1104, 1, '2026-10-31 14:51:00');
INSERT INTO public.stock_movements VALUES (1920, 4, 27, 2, 'sale', -1, 47, 'Sale INV-20261031-0013', 'sale', 1105, 1, '2026-10-31 15:26:00');
INSERT INTO public.stock_movements VALUES (1921, 8, 31, 2, 'sale', -1, 69, 'Sale INV-20261031-0013', 'sale', 1105, 1, '2026-10-31 15:26:00');
INSERT INTO public.stock_movements VALUES (1922, 9, 32, 2, 'sale', -4, 337, 'Sale INV-20261031-0013', 'sale', 1105, 1, '2026-10-31 15:26:00');
INSERT INTO public.stock_movements VALUES (1923, 16, 39, 2, 'sale', -1, 20, 'Sale INV-20261101-0011', 'sale', 1106, 1, '2026-11-01 04:08:00');
INSERT INTO public.stock_movements VALUES (1924, 2, 26, 2, 'sale', -2, 187, 'Sale INV-20261101-0011', 'sale', 1106, 1, '2026-11-01 04:08:00');
INSERT INTO public.stock_movements VALUES (1925, 6, 29, 2, 'sale', -1, 99, 'Sale INV-20261101-0012', 'sale', 1107, 1, '2026-11-01 05:25:00');
INSERT INTO public.stock_movements VALUES (1926, 10, 33, 2, 'sale', -2, 193, 'Sale INV-20261101-0012', 'sale', 1107, 1, '2026-11-01 05:25:00');
INSERT INTO public.stock_movements VALUES (1927, 7, 30, 2, 'sale', -3, 164, 'Sale INV-20261101-0012', 'sale', 1107, 1, '2026-11-01 05:25:00');
INSERT INTO public.stock_movements VALUES (1928, 20, 42, 2, 'sale', -1, 65, 'Sale INV-20261101-0013', 'sale', 1108, 1, '2026-11-01 05:44:00');
INSERT INTO public.stock_movements VALUES (1929, 14, 37, 2, 'sale', -1, 87, 'Sale INV-20261101-0014', 'sale', 1109, 1, '2026-11-01 05:51:00');
INSERT INTO public.stock_movements VALUES (1930, 1, 24, 2, 'sale', -4, 263, 'Sale INV-20261101-0014', 'sale', 1109, 1, '2026-11-01 05:51:00');
INSERT INTO public.stock_movements VALUES (1931, 12, 35, 2, 'sale', -1, 83, 'Sale INV-20261101-0015', 'sale', 1110, 1, '2026-11-01 10:28:00');
INSERT INTO public.stock_movements VALUES (1932, 15, 38, 2, 'sale', -1, 61, 'Sale INV-20261101-0016', 'sale', 1111, 1, '2026-11-01 10:44:00');
INSERT INTO public.stock_movements VALUES (1933, 8, 31, 2, 'sale', -1, 68, 'Sale INV-20261101-0017', 'sale', 1112, 1, '2026-11-01 15:08:00');
INSERT INTO public.stock_movements VALUES (1934, 9, 32, 2, 'sale', -4, 333, 'Sale INV-20261101-0017', 'sale', 1112, 1, '2026-11-01 15:08:00');
INSERT INTO public.stock_movements VALUES (1935, 12, 35, 2, 'sale', -1, 82, 'Sale INV-20261102-0009', 'sale', 1113, 1, '2026-11-02 04:02:00');
INSERT INTO public.stock_movements VALUES (1936, 7, 30, 2, 'sale', -3, 161, 'Sale INV-20261102-0009', 'sale', 1113, 1, '2026-11-02 04:02:00');
INSERT INTO public.stock_movements VALUES (1937, 1, 24, 2, 'sale', -4, 259, 'Sale INV-20261102-0010', 'sale', 1114, 1, '2026-11-02 04:40:00');
INSERT INTO public.stock_movements VALUES (1938, 18, 40, 2, 'sale', -1, 60, 'Sale INV-20261102-0011', 'sale', 1115, 1, '2026-11-02 06:26:00');
INSERT INTO public.stock_movements VALUES (1939, 10, 33, 2, 'sale', -2, 191, 'Sale INV-20261102-0011', 'sale', 1115, 1, '2026-11-02 06:26:00');
INSERT INTO public.stock_movements VALUES (1940, 14, 37, 2, 'sale', -1, 86, 'Sale INV-20261102-0011', 'sale', 1115, 1, '2026-11-02 06:26:00');
INSERT INTO public.stock_movements VALUES (1941, 16, 39, 2, 'sale', -1, 19, 'Sale INV-20261102-0012', 'sale', 1116, 1, '2026-11-02 06:48:00');
INSERT INTO public.stock_movements VALUES (1942, 9, 32, 2, 'sale', -5, 328, 'Sale INV-20261102-0013', 'sale', 1117, 1, '2026-11-02 09:46:00');
INSERT INTO public.stock_movements VALUES (1943, 6, 29, 2, 'sale', -1, 98, 'Sale INV-20261102-0013', 'sale', 1117, 1, '2026-11-02 09:46:00');
INSERT INTO public.stock_movements VALUES (1944, 2, 26, 2, 'sale', -3, 184, 'Sale INV-20261102-0013', 'sale', 1117, 1, '2026-11-02 09:46:00');
INSERT INTO public.stock_movements VALUES (1945, 15, 38, 2, 'sale', -1, 60, 'Sale INV-20261102-0014', 'sale', 1118, 1, '2026-11-02 13:41:00');
INSERT INTO public.stock_movements VALUES (1946, 8, 31, 2, 'sale', -1, 67, 'Sale INV-20261102-0014', 'sale', 1118, 1, '2026-11-02 13:41:00');
INSERT INTO public.stock_movements VALUES (1947, 12, 35, 2, 'sale', -1, 81, 'Sale INV-20261103-0010', 'sale', 1119, 1, '2026-11-03 05:56:00');
INSERT INTO public.stock_movements VALUES (1948, 2, 26, 2, 'sale', -3, 181, 'Sale INV-20261103-0010', 'sale', 1119, 1, '2026-11-03 05:56:00');
INSERT INTO public.stock_movements VALUES (1949, 9, 32, 2, 'sale', -5, 323, 'Sale INV-20261103-0011', 'sale', 1120, 1, '2026-11-03 07:46:00');
INSERT INTO public.stock_movements VALUES (1950, 8, 31, 2, 'sale', -1, 66, 'Sale INV-20261103-0012', 'sale', 1121, 1, '2026-11-03 07:51:00');
INSERT INTO public.stock_movements VALUES (1951, 7, 30, 2, 'sale', -3, 158, 'Sale INV-20261103-0012', 'sale', 1121, 1, '2026-11-03 07:51:00');
INSERT INTO public.stock_movements VALUES (1952, 4, 27, 2, 'sale', -1, 46, 'Sale INV-20261103-0012', 'sale', 1121, 1, '2026-11-03 07:51:00');
INSERT INTO public.stock_movements VALUES (1953, 10, 33, 2, 'sale', -3, 188, 'Sale INV-20261103-0013', 'sale', 1122, 1, '2026-11-03 10:08:00');
INSERT INTO public.stock_movements VALUES (1954, 18, 40, 2, 'sale', -1, 59, 'Sale INV-20261103-0013', 'sale', 1122, 1, '2026-11-03 10:08:00');
INSERT INTO public.stock_movements VALUES (1955, 6, 29, 2, 'sale', -1, 97, 'Sale INV-20261103-0013', 'sale', 1122, 1, '2026-11-03 10:08:00');
INSERT INTO public.stock_movements VALUES (1956, 20, 42, 2, 'sale', -1, 64, 'Sale INV-20261103-0014', 'sale', 1123, 1, '2026-11-03 10:57:00');
INSERT INTO public.stock_movements VALUES (1957, 1, 24, 2, 'sale', -4, 255, 'Sale INV-20261103-0015', 'sale', 1124, 1, '2026-11-03 13:03:00');
INSERT INTO public.stock_movements VALUES (1958, 16, 39, 2, 'sale', -1, 18, 'Sale INV-20261103-0016', 'sale', 1125, 1, '2026-11-03 14:41:00');
INSERT INTO public.stock_movements VALUES (1959, 14, 37, 2, 'sale', -1, 85, 'Sale INV-20261103-0017', 'sale', 1126, 1, '2026-11-03 15:16:00');
INSERT INTO public.stock_movements VALUES (1960, 7, 30, 2, 'sale', -3, 155, 'Sale INV-20261104-0009', 'sale', 1127, 1, '2026-11-04 05:56:00');
INSERT INTO public.stock_movements VALUES (1961, 6, 29, 2, 'sale', -1, 96, 'Sale INV-20261104-0009', 'sale', 1127, 1, '2026-11-04 05:56:00');
INSERT INTO public.stock_movements VALUES (1962, 20, 42, 2, 'sale', -1, 63, 'Sale INV-20261104-0009', 'sale', 1127, 1, '2026-11-04 05:56:00');
INSERT INTO public.stock_movements VALUES (1963, 16, 39, 2, 'sale', -1, 17, 'Sale INV-20261104-0010', 'sale', 1128, 1, '2026-11-04 06:27:00');
INSERT INTO public.stock_movements VALUES (1964, 2, 26, 2, 'sale', -2, 179, 'Sale INV-20261104-0010', 'sale', 1128, 1, '2026-11-04 06:27:00');
INSERT INTO public.stock_movements VALUES (1965, 9, 32, 2, 'sale', -5, 318, 'Sale INV-20261104-0011', 'sale', 1129, 1, '2026-11-04 07:09:00');
INSERT INTO public.stock_movements VALUES (1966, 4, 27, 2, 'sale', -1, 45, 'Sale INV-20261104-0011', 'sale', 1129, 1, '2026-11-04 07:09:00');
INSERT INTO public.stock_movements VALUES (1967, 1, 24, 2, 'sale', -4, 251, 'Sale INV-20261104-0012', 'sale', 1130, 1, '2026-11-04 08:20:00');
INSERT INTO public.stock_movements VALUES (1968, 8, 31, 2, 'sale', -1, 65, 'Sale INV-20261104-0013', 'sale', 1131, 1, '2026-11-04 08:21:00');
INSERT INTO public.stock_movements VALUES (1969, 14, 37, 2, 'sale', -1, 84, 'Sale INV-20261104-0014', 'sale', 1132, 1, '2026-11-04 12:20:00');
INSERT INTO public.stock_movements VALUES (1970, 10, 33, 2, 'sale', -3, 185, 'Sale INV-20261104-0014', 'sale', 1132, 1, '2026-11-04 12:20:00');
INSERT INTO public.stock_movements VALUES (1971, 12, 35, 2, 'sale', -1, 80, 'Sale INV-20261104-0015', 'sale', 1133, 1, '2026-11-04 13:22:00');
INSERT INTO public.stock_movements VALUES (1972, 15, 38, 2, 'sale', -1, 59, 'Sale INV-20261104-0015', 'sale', 1133, 1, '2026-11-04 13:22:00');
INSERT INTO public.stock_movements VALUES (1973, 6, 29, 2, 'sale', -2, 94, 'Sale INV-20261105-0013', 'sale', 1134, 1, '2026-11-05 07:24:00');
INSERT INTO public.stock_movements VALUES (1974, 9, 32, 2, 'sale', -5, 313, 'Sale INV-20261105-0014', 'sale', 1135, 1, '2026-11-05 07:36:00');
INSERT INTO public.stock_movements VALUES (1975, 7, 30, 2, 'sale', -3, 152, 'Sale INV-20261105-0015', 'sale', 1136, 1, '2026-11-05 08:39:00');
INSERT INTO public.stock_movements VALUES (1976, 10, 33, 2, 'sale', -2, 183, 'Sale INV-20261105-0016', 'sale', 1137, 1, '2026-11-05 10:05:00');
INSERT INTO public.stock_movements VALUES (1977, 12, 35, 2, 'sale', -1, 79, 'Sale INV-20261105-0016', 'sale', 1137, 1, '2026-11-05 10:05:00');
INSERT INTO public.stock_movements VALUES (1978, 1, 24, 2, 'sale', -4, 247, 'Sale INV-20261105-0017', 'sale', 1138, 1, '2026-11-05 13:50:00');
INSERT INTO public.stock_movements VALUES (1979, 13, 36, 2, 'sale', -1, 12, 'Sale INV-20261105-0017', 'sale', 1138, 1, '2026-11-05 13:50:00');
INSERT INTO public.stock_movements VALUES (1980, 16, 39, 2, 'sale', -1, 16, 'Sale INV-20261105-0018', 'sale', 1139, 1, '2026-11-05 13:53:00');
INSERT INTO public.stock_movements VALUES (1981, 8, 31, 2, 'sale', -1, 64, 'Sale INV-20261105-0018', 'sale', 1139, 1, '2026-11-05 13:53:00');
INSERT INTO public.stock_movements VALUES (1982, 14, 37, 2, 'sale', -1, 83, 'Sale INV-20261105-0019', 'sale', 1140, 1, '2026-11-05 14:23:00');
INSERT INTO public.stock_movements VALUES (1983, 20, 42, 2, 'sale', -1, 62, 'Sale INV-20261105-0019', 'sale', 1140, 1, '2026-11-05 14:23:00');
INSERT INTO public.stock_movements VALUES (1984, 2, 26, 2, 'sale', -2, 177, 'Sale INV-20261105-0019', 'sale', 1140, 1, '2026-11-05 14:23:00');
INSERT INTO public.stock_movements VALUES (1985, 18, 40, 2, 'sale', -1, 58, 'Sale INV-20261105-0020', 'sale', 1141, 1, '2026-11-05 15:55:00');
INSERT INTO public.stock_movements VALUES (1986, 10, 33, 2, 'sale', -2, 181, 'Sale INV-20261106-0011', 'sale', 1142, 1, '2026-11-06 05:09:00');
INSERT INTO public.stock_movements VALUES (1987, 20, 42, 2, 'sale', -1, 61, 'Sale INV-20261106-0011', 'sale', 1142, 1, '2026-11-06 05:09:00');
INSERT INTO public.stock_movements VALUES (1988, 15, 38, 2, 'sale', -1, 58, 'Sale INV-20261106-0011', 'sale', 1142, 1, '2026-11-06 05:09:00');
INSERT INTO public.stock_movements VALUES (1989, 9, 32, 2, 'sale', -5, 308, 'Sale INV-20261106-0012', 'sale', 1143, 1, '2026-11-06 05:15:00');
INSERT INTO public.stock_movements VALUES (1990, 2, 26, 2, 'sale', -2, 175, 'Sale INV-20261106-0012', 'sale', 1143, 1, '2026-11-06 05:15:00');
INSERT INTO public.stock_movements VALUES (1991, 7, 30, 2, 'sale', -3, 149, 'Sale INV-20261106-0013', 'sale', 1144, 1, '2026-11-06 06:52:00');
INSERT INTO public.stock_movements VALUES (1992, 1, 24, 2, 'sale', -4, 243, 'Sale INV-20261106-0013', 'sale', 1144, 1, '2026-11-06 06:52:00');
INSERT INTO public.stock_movements VALUES (1993, 12, 35, 2, 'sale', -1, 78, 'Sale INV-20261106-0014', 'sale', 1145, 1, '2026-11-06 08:18:00');
INSERT INTO public.stock_movements VALUES (1994, 4, 27, 2, 'sale', -1, 44, 'Sale INV-20261106-0014', 'sale', 1145, 1, '2026-11-06 08:18:00');
INSERT INTO public.stock_movements VALUES (1995, 8, 31, 2, 'sale', -1, 63, 'Sale INV-20261106-0015', 'sale', 1146, 1, '2026-11-06 08:23:00');
INSERT INTO public.stock_movements VALUES (1996, 18, 40, 2, 'sale', -1, 57, 'Sale INV-20261106-0015', 'sale', 1146, 1, '2026-11-06 08:23:00');
INSERT INTO public.stock_movements VALUES (1997, 14, 37, 2, 'sale', -1, 82, 'Sale INV-20261106-0016', 'sale', 1147, 1, '2026-11-06 09:11:00');
INSERT INTO public.stock_movements VALUES (1998, 6, 29, 2, 'sale', -2, 92, 'Sale INV-20261106-0017', 'sale', 1148, 1, '2026-11-06 15:27:00');
INSERT INTO public.stock_movements VALUES (1999, 1, 24, 2, 'sale', -3, 240, 'Sale INV-20261107-0009', 'sale', 1149, 1, '2026-11-07 04:13:00');
INSERT INTO public.stock_movements VALUES (2000, 4, 27, 2, 'sale', -1, 43, 'Sale INV-20261107-0009', 'sale', 1149, 1, '2026-11-07 04:13:00');
INSERT INTO public.stock_movements VALUES (2001, 8, 31, 2, 'sale', -1, 62, 'Sale INV-20261107-0009', 'sale', 1149, 1, '2026-11-07 04:13:00');
INSERT INTO public.stock_movements VALUES (2002, 6, 29, 2, 'sale', -1, 91, 'Sale INV-20261107-0010', 'sale', 1150, 1, '2026-11-07 07:37:00');
INSERT INTO public.stock_movements VALUES (2003, 9, 32, 2, 'sale', -4, 304, 'Sale INV-20261107-0011', 'sale', 1151, 1, '2026-11-07 10:55:00');
INSERT INTO public.stock_movements VALUES (2004, 16, 39, 2, 'sale', -1, 15, 'Sale INV-20261107-0011', 'sale', 1151, 1, '2026-11-07 10:55:00');
INSERT INTO public.stock_movements VALUES (2005, 10, 33, 2, 'sale', -2, 179, 'Sale INV-20261107-0011', 'sale', 1151, 1, '2026-11-07 10:55:00');
INSERT INTO public.stock_movements VALUES (2006, 7, 30, 2, 'sale', -3, 146, 'Sale INV-20261107-0012', 'sale', 1152, 1, '2026-11-07 11:04:00');
INSERT INTO public.stock_movements VALUES (2007, 12, 35, 2, 'sale', -1, 77, 'Sale INV-20261107-0013', 'sale', 1153, 1, '2026-11-07 12:26:00');
INSERT INTO public.stock_movements VALUES (2008, 2, 26, 2, 'sale', -2, 173, 'Sale INV-20261107-0013', 'sale', 1153, 1, '2026-11-07 12:26:00');
INSERT INTO public.stock_movements VALUES (2009, 6, 29, 2, 'sale', -1, 90, 'Sale INV-20261108-0008', 'sale', 1154, 1, '2026-11-08 04:28:00');
INSERT INTO public.stock_movements VALUES (2010, 10, 33, 2, 'sale', -2, 177, 'Sale INV-20261108-0009', 'sale', 1155, 1, '2026-11-08 06:15:00');
INSERT INTO public.stock_movements VALUES (2011, 4, 27, 2, 'sale', -1, 42, 'Sale INV-20261108-0009', 'sale', 1155, 1, '2026-11-08 06:15:00');
INSERT INTO public.stock_movements VALUES (2012, 18, 40, 2, 'sale', -1, 56, 'Sale INV-20261108-0010', 'sale', 1156, 1, '2026-11-08 06:32:00');
INSERT INTO public.stock_movements VALUES (2013, 13, 36, 2, 'sale', -1, 11, 'Sale INV-20261108-0010', 'sale', 1156, 1, '2026-11-08 06:32:00');
INSERT INTO public.stock_movements VALUES (2014, 7, 30, 2, 'sale', -3, 143, 'Sale INV-20261108-0011', 'sale', 1157, 1, '2026-11-08 06:34:00');
INSERT INTO public.stock_movements VALUES (2015, 12, 35, 2, 'sale', -1, 76, 'Sale INV-20261108-0011', 'sale', 1157, 1, '2026-11-08 06:34:00');
INSERT INTO public.stock_movements VALUES (2016, 16, 39, 2, 'sale', -1, 14, 'Sale INV-20261108-0012', 'sale', 1158, 1, '2026-11-08 13:01:00');
INSERT INTO public.stock_movements VALUES (2017, 8, 31, 2, 'sale', -1, 61, 'Sale INV-20261108-0013', 'sale', 1159, 1, '2026-11-08 13:28:00');
INSERT INTO public.stock_movements VALUES (2018, 9, 32, 2, 'sale', -4, 300, 'Sale INV-20261108-0014', 'sale', 1160, 1, '2026-11-08 13:32:00');
INSERT INTO public.stock_movements VALUES (2019, 2, 26, 2, 'sale', -2, 171, 'Sale INV-20261108-0014', 'sale', 1160, 1, '2026-11-08 13:32:00');
INSERT INTO public.stock_movements VALUES (2020, 1, 24, 2, 'sale', -3, 237, 'Sale INV-20261108-0014', 'sale', 1160, 1, '2026-11-08 13:32:00');
INSERT INTO public.stock_movements VALUES (2021, 6, 29, 2, 'sale', -1, 89, 'Sale INV-20261109-0009', 'sale', 1161, 1, '2026-11-09 04:47:00');
INSERT INTO public.stock_movements VALUES (2022, 12, 35, 2, 'sale', -2, 74, 'Sale INV-20261109-0010', 'sale', 1162, 1, '2026-11-09 06:45:00');
INSERT INTO public.stock_movements VALUES (2023, 18, 40, 2, 'sale', -1, 55, 'Sale INV-20261109-0011', 'sale', 1163, 1, '2026-11-09 07:37:00');
INSERT INTO public.stock_movements VALUES (2024, 9, 32, 2, 'sale', -5, 295, 'Sale INV-20261109-0011', 'sale', 1163, 1, '2026-11-09 07:37:00');
INSERT INTO public.stock_movements VALUES (2025, 14, 37, 2, 'sale', -1, 81, 'Sale INV-20261109-0011', 'sale', 1163, 1, '2026-11-09 07:37:00');
INSERT INTO public.stock_movements VALUES (2026, 8, 31, 2, 'sale', -1, 60, 'Sale INV-20261109-0012', 'sale', 1164, 1, '2026-11-09 09:07:00');
INSERT INTO public.stock_movements VALUES (2027, 4, 27, 2, 'sale', -1, 41, 'Sale INV-20261109-0013', 'sale', 1165, 1, '2026-11-09 11:24:00');
INSERT INTO public.stock_movements VALUES (2028, 20, 42, 2, 'sale', -1, 60, 'Sale INV-20261109-0013', 'sale', 1165, 1, '2026-11-09 11:24:00');
INSERT INTO public.stock_movements VALUES (2029, 10, 33, 2, 'sale', -2, 175, 'Sale INV-20261109-0014', 'sale', 1166, 1, '2026-11-09 12:08:00');
INSERT INTO public.stock_movements VALUES (2030, 7, 30, 2, 'sale', -3, 140, 'Sale INV-20261109-0015', 'sale', 1167, 1, '2026-11-09 14:58:00');
INSERT INTO public.stock_movements VALUES (2031, 1, 24, 2, 'sale', -4, 233, 'Sale INV-20261109-0015', 'sale', 1167, 1, '2026-11-09 14:58:00');
INSERT INTO public.stock_movements VALUES (2032, 2, 26, 2, 'sale', -2, 169, 'Sale INV-20261109-0015', 'sale', 1167, 1, '2026-11-09 14:58:00');
INSERT INTO public.stock_movements VALUES (2033, 7, 30, 2, 'sale', -3, 137, 'Sale INV-20261110-0009', 'sale', 1168, 1, '2026-11-10 06:19:00');
INSERT INTO public.stock_movements VALUES (2034, 12, 35, 2, 'sale', -1, 73, 'Sale INV-20261110-0009', 'sale', 1168, 1, '2026-11-10 06:19:00');
INSERT INTO public.stock_movements VALUES (2035, 14, 37, 2, 'sale', -1, 80, 'Sale INV-20261110-0009', 'sale', 1168, 1, '2026-11-10 06:19:00');
INSERT INTO public.stock_movements VALUES (2036, 9, 32, 2, 'sale', -5, 290, 'Sale INV-20261110-0010', 'sale', 1169, 1, '2026-11-10 07:49:00');
INSERT INTO public.stock_movements VALUES (2037, 10, 33, 2, 'sale', -3, 172, 'Sale INV-20261110-0011', 'sale', 1170, 1, '2026-11-10 08:30:00');
INSERT INTO public.stock_movements VALUES (2038, 6, 29, 2, 'sale', -1, 88, 'Sale INV-20261110-0012', 'sale', 1171, 1, '2026-11-10 09:24:00');
INSERT INTO public.stock_movements VALUES (2039, 20, 42, 2, 'sale', -1, 59, 'Sale INV-20261110-0013', 'sale', 1172, 1, '2026-11-10 10:57:00');
INSERT INTO public.stock_movements VALUES (2040, 8, 31, 2, 'sale', -1, 59, 'Sale INV-20261110-0014', 'sale', 1173, 1, '2026-11-10 12:28:00');
INSERT INTO public.stock_movements VALUES (2041, 1, 24, 2, 'sale', -4, 229, 'Sale INV-20261110-0014', 'sale', 1173, 1, '2026-11-10 12:28:00');
INSERT INTO public.stock_movements VALUES (2042, 16, 39, 2, 'sale', -1, 13, 'Sale INV-20261110-0015', 'sale', 1174, 1, '2026-11-10 13:48:00');
INSERT INTO public.stock_movements VALUES (2043, 2, 26, 2, 'sale', -3, 166, 'Sale INV-20261110-0016', 'sale', 1175, 1, '2026-11-10 14:48:00');
INSERT INTO public.stock_movements VALUES (2044, 18, 40, 2, 'sale', -1, 54, 'Sale INV-20261110-0017', 'sale', 1176, 1, '2026-11-10 15:44:00');
INSERT INTO public.stock_movements VALUES (2045, 10, 33, 2, 'sale', -3, 169, 'Sale INV-20261111-0010', 'sale', 1177, 1, '2026-11-11 10:03:00');
INSERT INTO public.stock_movements VALUES (2046, 8, 31, 2, 'sale', -1, 58, 'Sale INV-20261111-0010', 'sale', 1177, 1, '2026-11-11 10:03:00');
INSERT INTO public.stock_movements VALUES (2047, 14, 37, 2, 'sale', -1, 79, 'Sale INV-20261111-0010', 'sale', 1177, 1, '2026-11-11 10:03:00');
INSERT INTO public.stock_movements VALUES (2048, 9, 32, 2, 'sale', -5, 285, 'Sale INV-20261111-0011', 'sale', 1178, 1, '2026-11-11 10:55:00');
INSERT INTO public.stock_movements VALUES (2049, 1, 24, 2, 'sale', -4, 225, 'Sale INV-20261111-0012', 'sale', 1179, 1, '2026-11-11 12:04:00');
INSERT INTO public.stock_movements VALUES (2050, 7, 30, 2, 'sale', -3, 134, 'Sale INV-20261111-0013', 'sale', 1180, 1, '2026-11-11 13:22:00');
INSERT INTO public.stock_movements VALUES (2051, 6, 29, 2, 'sale', -1, 87, 'Sale INV-20261111-0013', 'sale', 1180, 1, '2026-11-11 13:22:00');
INSERT INTO public.stock_movements VALUES (2052, 20, 42, 2, 'sale', -1, 58, 'Sale INV-20261111-0013', 'sale', 1180, 1, '2026-11-11 13:22:00');
INSERT INTO public.stock_movements VALUES (2053, 12, 35, 2, 'sale', -1, 72, 'Sale INV-20261111-0014', 'sale', 1181, 1, '2026-11-11 14:06:00');
INSERT INTO public.stock_movements VALUES (2054, 2, 26, 2, 'sale', -2, 164, 'Sale INV-20261111-0014', 'sale', 1181, 1, '2026-11-11 14:06:00');
INSERT INTO public.stock_movements VALUES (2055, 16, 39, 2, 'sale', -1, 12, 'Sale INV-20261111-0015', 'sale', 1182, 1, '2026-11-11 14:27:00');
INSERT INTO public.stock_movements VALUES (2056, 9, 32, 2, 'sale', -5, 280, 'Sale INV-20261112-0009', 'sale', 1183, 1, '2026-11-12 10:05:00');
INSERT INTO public.stock_movements VALUES (2057, 18, 40, 2, 'sale', -1, 53, 'Sale INV-20261112-0009', 'sale', 1183, 1, '2026-11-12 10:05:00');
INSERT INTO public.stock_movements VALUES (2058, 7, 30, 2, 'sale', -3, 131, 'Sale INV-20261112-0010', 'sale', 1184, 1, '2026-11-12 10:30:00');
INSERT INTO public.stock_movements VALUES (2059, 1, 24, 2, 'sale', -4, 221, 'Sale INV-20261112-0010', 'sale', 1184, 1, '2026-11-12 10:30:00');
INSERT INTO public.stock_movements VALUES (2060, 10, 33, 2, 'sale', -2, 167, 'Sale INV-20261112-0011', 'sale', 1185, 1, '2026-11-12 10:59:00');
INSERT INTO public.stock_movements VALUES (2061, 12, 35, 2, 'sale', -1, 71, 'Sale INV-20261112-0012', 'sale', 1186, 1, '2026-11-12 12:49:00');
INSERT INTO public.stock_movements VALUES (2062, 14, 37, 2, 'sale', -1, 78, 'Sale INV-20261112-0013', 'sale', 1187, 1, '2026-11-12 15:18:00');
INSERT INTO public.stock_movements VALUES (2063, 2, 26, 2, 'sale', -2, 162, 'Sale INV-20261112-0013', 'sale', 1187, 1, '2026-11-12 15:18:00');
INSERT INTO public.stock_movements VALUES (2064, 15, 38, 2, 'sale', -1, 57, 'Sale INV-20261112-0013', 'sale', 1187, 1, '2026-11-12 15:18:00');
INSERT INTO public.stock_movements VALUES (2065, 6, 29, 2, 'sale', -1, 86, 'Sale INV-20261112-0014', 'sale', 1188, 1, '2026-11-12 15:51:00');
INSERT INTO public.stock_movements VALUES (2066, 8, 31, 2, 'sale', -1, 57, 'Sale INV-20261112-0014', 'sale', 1188, 1, '2026-11-12 15:51:00');
INSERT INTO public.stock_movements VALUES (2067, 4, 27, 2, 'sale', -1, 40, 'Sale INV-20261112-0014', 'sale', 1188, 1, '2026-11-12 15:51:00');
INSERT INTO public.stock_movements VALUES (2068, 8, 31, 2, 'sale', -1, 56, 'Sale INV-20261113-0008', 'sale', 1189, 1, '2026-11-13 04:44:00');
INSERT INTO public.stock_movements VALUES (2069, 4, 27, 2, 'sale', -1, 39, 'Sale INV-20261113-0008', 'sale', 1189, 1, '2026-11-13 04:44:00');
INSERT INTO public.stock_movements VALUES (2070, 14, 37, 2, 'sale', -1, 77, 'Sale INV-20261113-0009', 'sale', 1190, 1, '2026-11-13 05:21:00');
INSERT INTO public.stock_movements VALUES (2071, 12, 35, 2, 'sale', -1, 70, 'Sale INV-20261113-0010', 'sale', 1191, 1, '2026-11-13 08:04:00');
INSERT INTO public.stock_movements VALUES (2072, 1, 24, 2, 'sale', -4, 217, 'Sale INV-20261113-0010', 'sale', 1191, 1, '2026-11-13 08:04:00');
INSERT INTO public.stock_movements VALUES (2073, 6, 29, 2, 'sale', -1, 85, 'Sale INV-20261113-0011', 'sale', 1192, 1, '2026-11-13 10:57:00');
INSERT INTO public.stock_movements VALUES (2074, 20, 42, 2, 'sale', -1, 57, 'Sale INV-20261113-0011', 'sale', 1192, 1, '2026-11-13 10:57:00');
INSERT INTO public.stock_movements VALUES (2075, 2, 26, 2, 'sale', -2, 160, 'Sale INV-20261113-0012', 'sale', 1193, 1, '2026-11-13 12:28:00');
INSERT INTO public.stock_movements VALUES (2076, 10, 33, 2, 'sale', -3, 164, 'Sale INV-20261113-0012', 'sale', 1193, 1, '2026-11-13 12:28:00');
INSERT INTO public.stock_movements VALUES (2077, 7, 30, 2, 'sale', -3, 128, 'Sale INV-20261113-0012', 'sale', 1193, 1, '2026-11-13 12:28:00');
INSERT INTO public.stock_movements VALUES (2078, 9, 32, 2, 'sale', -5, 275, 'Sale INV-20261113-0013', 'sale', 1194, 1, '2026-11-13 13:54:00');
INSERT INTO public.stock_movements VALUES (2079, 2, 26, 2, 'sale', -2, 158, 'Sale INV-20261114-0008', 'sale', 1195, 1, '2026-11-14 05:18:00');
INSERT INTO public.stock_movements VALUES (2080, 8, 31, 2, 'sale', -1, 55, 'Sale INV-20261114-0009', 'sale', 1196, 1, '2026-11-14 07:40:00');
INSERT INTO public.stock_movements VALUES (2081, 1, 24, 2, 'sale', -4, 213, 'Sale INV-20261114-0010', 'sale', 1197, 1, '2026-11-14 08:21:00');
INSERT INTO public.stock_movements VALUES (2082, 12, 35, 2, 'sale', -1, 69, 'Sale INV-20261114-0010', 'sale', 1197, 1, '2026-11-14 08:21:00');
INSERT INTO public.stock_movements VALUES (2083, 9, 32, 2, 'sale', -4, 271, 'Sale INV-20261114-0010', 'sale', 1197, 1, '2026-11-14 08:21:00');
INSERT INTO public.stock_movements VALUES (2084, 10, 33, 2, 'sale', -2, 162, 'Sale INV-20261114-0011', 'sale', 1198, 1, '2026-11-14 09:28:00');
INSERT INTO public.stock_movements VALUES (2085, 14, 37, 2, 'sale', -1, 76, 'Sale INV-20261114-0012', 'sale', 1199, 1, '2026-11-14 09:43:00');
INSERT INTO public.stock_movements VALUES (2086, 7, 30, 2, 'sale', -2, 126, 'Sale INV-20261114-0013', 'sale', 1200, 1, '2026-11-14 13:11:00');
INSERT INTO public.stock_movements VALUES (2087, 18, 40, 2, 'sale', -1, 52, 'Sale INV-20261114-0014', 'sale', 1201, 1, '2026-11-14 13:57:00');
INSERT INTO public.stock_movements VALUES (2088, 6, 29, 2, 'sale', -1, 84, 'Sale INV-20261114-0014', 'sale', 1201, 1, '2026-11-14 13:57:00');
INSERT INTO public.stock_movements VALUES (2089, 4, 27, 2, 'sale', -1, 38, 'Sale INV-20261114-0014', 'sale', 1201, 1, '2026-11-14 13:57:00');
INSERT INTO public.stock_movements VALUES (2090, 2, 26, 2, 'sale', -2, 156, 'Sale INV-20261115-0009', 'sale', 1202, 1, '2026-11-15 04:50:00');
INSERT INTO public.stock_movements VALUES (2091, 13, 36, 2, 'sale', -1, 10, 'Sale INV-20261115-0010', 'sale', 1203, 1, '2026-11-15 07:04:00');
INSERT INTO public.stock_movements VALUES (2092, 9, 32, 2, 'sale', -4, 267, 'Sale INV-20261115-0010', 'sale', 1203, 1, '2026-11-15 07:04:00');
INSERT INTO public.stock_movements VALUES (2093, 4, 27, 2, 'sale', -1, 37, 'Sale INV-20261115-0010', 'sale', 1203, 1, '2026-11-15 07:04:00');
INSERT INTO public.stock_movements VALUES (2094, 1, 24, 2, 'sale', -3, 210, 'Sale INV-20261115-0011', 'sale', 1204, 1, '2026-11-15 07:28:00');
INSERT INTO public.stock_movements VALUES (2095, 7, 30, 2, 'sale', -2, 124, 'Sale INV-20261115-0011', 'sale', 1204, 1, '2026-11-15 07:28:00');
INSERT INTO public.stock_movements VALUES (2096, 6, 29, 2, 'sale', -1, 83, 'Sale INV-20261115-0011', 'sale', 1204, 1, '2026-11-15 07:28:00');
INSERT INTO public.stock_movements VALUES (2097, 10, 33, 2, 'sale', -2, 160, 'Sale INV-20261115-0012', 'sale', 1205, 1, '2026-11-15 08:40:00');
INSERT INTO public.stock_movements VALUES (2098, 14, 37, 2, 'sale', -1, 75, 'Sale INV-20261115-0013', 'sale', 1206, 1, '2026-11-15 12:30:00');
INSERT INTO public.stock_movements VALUES (2099, 12, 35, 2, 'sale', -1, 68, 'Sale INV-20261115-0014', 'sale', 1207, 1, '2026-11-15 13:05:00');
INSERT INTO public.stock_movements VALUES (2100, 18, 40, 2, 'sale', -1, 51, 'Sale INV-20261115-0015', 'sale', 1208, 1, '2026-11-15 14:06:00');
INSERT INTO public.stock_movements VALUES (2101, 18, 40, 2, 'sale', -1, 50, 'Sale INV-20261116-0010', 'sale', 1209, 1, '2026-11-16 04:33:00');
INSERT INTO public.stock_movements VALUES (2102, 12, 35, 2, 'sale', -1, 67, 'Sale INV-20261116-0010', 'sale', 1209, 1, '2026-11-16 04:33:00');
INSERT INTO public.stock_movements VALUES (2103, 2, 26, 2, 'sale', -3, 153, 'Sale INV-20261116-0010', 'sale', 1209, 1, '2026-11-16 04:33:00');
INSERT INTO public.stock_movements VALUES (2104, 7, 30, 2, 'sale', -3, 121, 'Sale INV-20261116-0011', 'sale', 1210, 1, '2026-11-16 06:35:00');
INSERT INTO public.stock_movements VALUES (2105, 1, 24, 2, 'sale', -4, 206, 'Sale INV-20261116-0012', 'sale', 1211, 1, '2026-11-16 07:08:00');
INSERT INTO public.stock_movements VALUES (2106, 10, 33, 2, 'sale', -3, 157, 'Sale INV-20261116-0013', 'sale', 1212, 1, '2026-11-16 08:57:00');
INSERT INTO public.stock_movements VALUES (2107, 14, 37, 2, 'sale', -1, 74, 'Sale INV-20261116-0014', 'sale', 1213, 1, '2026-11-16 09:16:00');
INSERT INTO public.stock_movements VALUES (2108, 6, 29, 2, 'sale', -2, 81, 'Sale INV-20261116-0015', 'sale', 1214, 1, '2026-11-16 10:00:00');
INSERT INTO public.stock_movements VALUES (2109, 8, 31, 2, 'sale', -1, 54, 'Sale INV-20261116-0016', 'sale', 1215, 1, '2026-11-16 13:56:00');
INSERT INTO public.stock_movements VALUES (2110, 9, 32, 2, 'sale', -5, 262, 'Sale INV-20261116-0017', 'sale', 1216, 1, '2026-11-16 15:10:00');
INSERT INTO public.stock_movements VALUES (2111, 18, 40, 2, 'sale', -1, 49, 'Sale INV-20261117-0011', 'sale', 1217, 1, '2026-11-17 05:18:00');
INSERT INTO public.stock_movements VALUES (2112, 2, 26, 2, 'sale', -2, 151, 'Sale INV-20261117-0011', 'sale', 1217, 1, '2026-11-17 05:18:00');
INSERT INTO public.stock_movements VALUES (2113, 14, 37, 2, 'sale', -1, 73, 'Sale INV-20261117-0012', 'sale', 1218, 1, '2026-11-17 06:53:00');
INSERT INTO public.stock_movements VALUES (2114, 1, 24, 2, 'sale', -4, 202, 'Sale INV-20261117-0012', 'sale', 1218, 1, '2026-11-17 06:53:00');
INSERT INTO public.stock_movements VALUES (2115, 10, 33, 2, 'sale', -4, 153, 'Sale INV-20261117-0013', 'sale', 1219, 1, '2026-11-17 07:03:00');
INSERT INTO public.stock_movements VALUES (2116, 9, 32, 2, 'sale', -5, 257, 'Sale INV-20261117-0013', 'sale', 1219, 1, '2026-11-17 07:03:00');
INSERT INTO public.stock_movements VALUES (2117, 7, 30, 2, 'sale', -3, 118, 'Sale INV-20261117-0014', 'sale', 1220, 1, '2026-11-17 09:58:00');
INSERT INTO public.stock_movements VALUES (2118, 6, 29, 2, 'sale', -1, 80, 'Sale INV-20261117-0014', 'sale', 1220, 1, '2026-11-17 09:58:00');
INSERT INTO public.stock_movements VALUES (2119, 4, 27, 2, 'sale', -1, 36, 'Sale INV-20261117-0015', 'sale', 1221, 1, '2026-11-17 11:02:00');
INSERT INTO public.stock_movements VALUES (2120, 8, 31, 2, 'sale', -1, 53, 'Sale INV-20261117-0016', 'sale', 1222, 1, '2026-11-17 13:32:00');
INSERT INTO public.stock_movements VALUES (2121, 12, 35, 2, 'sale', -2, 65, 'Sale INV-20261117-0017', 'sale', 1223, 1, '2026-11-17 14:09:00');
INSERT INTO public.stock_movements VALUES (2122, 9, 32, 2, 'sale', -5, 252, 'Sale INV-20261118-0010', 'sale', 1224, 1, '2026-11-18 04:11:00');
INSERT INTO public.stock_movements VALUES (2123, 10, 33, 2, 'sale', -4, 149, 'Sale INV-20261118-0011', 'sale', 1225, 1, '2026-11-18 04:54:00');
INSERT INTO public.stock_movements VALUES (2124, 7, 30, 2, 'sale', -3, 115, 'Sale INV-20261118-0012', 'sale', 1226, 1, '2026-11-18 05:30:00');
INSERT INTO public.stock_movements VALUES (2125, 6, 29, 2, 'sale', -2, 78, 'Sale INV-20261118-0013', 'sale', 1227, 1, '2026-11-18 06:34:00');
INSERT INTO public.stock_movements VALUES (2126, 2, 26, 2, 'sale', -2, 149, 'Sale INV-20261118-0014', 'sale', 1228, 1, '2026-11-18 07:40:00');
INSERT INTO public.stock_movements VALUES (2127, 8, 31, 2, 'sale', -1, 52, 'Sale INV-20261118-0015', 'sale', 1229, 1, '2026-11-18 07:44:00');
INSERT INTO public.stock_movements VALUES (2128, 14, 37, 2, 'sale', -1, 72, 'Sale INV-20261118-0016', 'sale', 1230, 1, '2026-11-18 07:59:00');
INSERT INTO public.stock_movements VALUES (2129, 13, 36, 2, 'sale', -1, 9, 'Sale INV-20261118-0017', 'sale', 1231, 1, '2026-11-18 08:11:00');
INSERT INTO public.stock_movements VALUES (2130, 1, 24, 2, 'sale', -4, 198, 'Sale INV-20261118-0018', 'sale', 1232, 1, '2026-11-18 08:30:00');
INSERT INTO public.stock_movements VALUES (2131, 18, 40, 2, 'sale', -1, 48, 'Sale INV-20261118-0019', 'sale', 1233, 1, '2026-11-18 08:58:00');
INSERT INTO public.stock_movements VALUES (2132, 15, 38, 2, 'sale', -1, 56, 'Sale INV-20261118-0020', 'sale', 1234, 1, '2026-11-18 09:50:00');
INSERT INTO public.stock_movements VALUES (2133, 12, 35, 2, 'sale', -1, 64, 'Sale INV-20261118-0020', 'sale', 1234, 1, '2026-11-18 09:50:00');
INSERT INTO public.stock_movements VALUES (2134, 4, 27, 2, 'sale', -1, 35, 'Sale INV-20261118-0021', 'sale', 1235, 1, '2026-11-18 15:45:00');
INSERT INTO public.stock_movements VALUES (2135, 6, 29, 2, 'sale', -1, 77, 'Sale INV-20261119-0009', 'sale', 1236, 1, '2026-11-19 07:57:00');
INSERT INTO public.stock_movements VALUES (2136, 9, 32, 2, 'sale', -5, 247, 'Sale INV-20261119-0009', 'sale', 1236, 1, '2026-11-19 07:57:00');
INSERT INTO public.stock_movements VALUES (2137, 4, 27, 2, 'sale', -1, 34, 'Sale INV-20261119-0010', 'sale', 1237, 1, '2026-11-19 10:28:00');
INSERT INTO public.stock_movements VALUES (2138, 14, 37, 2, 'sale', -1, 71, 'Sale INV-20261119-0010', 'sale', 1237, 1, '2026-11-19 10:28:00');
INSERT INTO public.stock_movements VALUES (2139, 10, 33, 2, 'sale', -3, 146, 'Sale INV-20261119-0011', 'sale', 1238, 1, '2026-11-19 10:41:00');
INSERT INTO public.stock_movements VALUES (2140, 12, 35, 2, 'sale', -2, 62, 'Sale INV-20261119-0012', 'sale', 1239, 1, '2026-11-19 11:25:00');
INSERT INTO public.stock_movements VALUES (2141, 1, 24, 2, 'sale', -4, 194, 'Sale INV-20261119-0013', 'sale', 1240, 1, '2026-11-19 11:57:00');
INSERT INTO public.stock_movements VALUES (2142, 18, 40, 2, 'sale', -1, 47, 'Sale INV-20261119-0014', 'sale', 1241, 1, '2026-11-19 12:24:00');
INSERT INTO public.stock_movements VALUES (2143, 7, 30, 2, 'sale', -3, 112, 'Sale INV-20261119-0015', 'sale', 1242, 1, '2026-11-19 14:07:00');
INSERT INTO public.stock_movements VALUES (2144, 2, 26, 2, 'sale', -2, 147, 'Sale INV-20261119-0015', 'sale', 1242, 1, '2026-11-19 14:07:00');
INSERT INTO public.stock_movements VALUES (2145, 8, 31, 2, 'sale', -1, 51, 'Sale INV-20261119-0016', 'sale', 1243, 1, '2026-11-19 15:19:00');
INSERT INTO public.stock_movements VALUES (2146, 4, 27, 2, 'sale', -1, 33, 'Sale INV-20261120-0010', 'sale', 1244, 1, '2026-11-20 05:46:00');
INSERT INTO public.stock_movements VALUES (2147, 8, 31, 2, 'sale', -1, 50, 'Sale INV-20261120-0011', 'sale', 1245, 1, '2026-11-20 06:18:00');
INSERT INTO public.stock_movements VALUES (2148, 10, 33, 2, 'sale', -4, 142, 'Sale INV-20261120-0012', 'sale', 1246, 1, '2026-11-20 06:46:00');
INSERT INTO public.stock_movements VALUES (2149, 1, 24, 2, 'sale', -4, 190, 'Sale INV-20261120-0013', 'sale', 1247, 1, '2026-11-20 06:51:00');
INSERT INTO public.stock_movements VALUES (2150, 18, 40, 2, 'sale', -1, 46, 'Sale INV-20261120-0013', 'sale', 1247, 1, '2026-11-20 06:51:00');
INSERT INTO public.stock_movements VALUES (2151, 12, 35, 2, 'sale', -2, 60, 'Sale INV-20261120-0014', 'sale', 1248, 1, '2026-11-20 07:08:00');
INSERT INTO public.stock_movements VALUES (2152, 14, 37, 2, 'sale', -1, 70, 'Sale INV-20261120-0014', 'sale', 1248, 1, '2026-11-20 07:08:00');
INSERT INTO public.stock_movements VALUES (2153, 6, 29, 2, 'sale', -1, 76, 'Sale INV-20261120-0014', 'sale', 1248, 1, '2026-11-20 07:08:00');
INSERT INTO public.stock_movements VALUES (2154, 15, 38, 2, 'sale', -1, 55, 'Sale INV-20261120-0015', 'sale', 1249, 1, '2026-11-20 09:15:00');
INSERT INTO public.stock_movements VALUES (2155, 20, 42, 2, 'sale', -1, 56, 'Sale INV-20261120-0015', 'sale', 1249, 1, '2026-11-20 09:15:00');
INSERT INTO public.stock_movements VALUES (2156, 9, 32, 2, 'sale', -5, 242, 'Sale INV-20261120-0015', 'sale', 1249, 1, '2026-11-20 09:15:00');
INSERT INTO public.stock_movements VALUES (2157, 7, 30, 2, 'sale', -3, 109, 'Sale INV-20261120-0016', 'sale', 1250, 1, '2026-11-20 10:00:00');
INSERT INTO public.stock_movements VALUES (2158, 2, 26, 2, 'sale', -3, 144, 'Sale INV-20261120-0016', 'sale', 1250, 1, '2026-11-20 10:00:00');
INSERT INTO public.stock_movements VALUES (2159, 10, 33, 2, 'sale', -3, 139, 'Sale INV-20261121-0009', 'sale', 1251, 1, '2026-11-21 06:27:00');
INSERT INTO public.stock_movements VALUES (2160, 8, 31, 2, 'sale', -1, 49, 'Sale INV-20261121-0009', 'sale', 1251, 1, '2026-11-21 06:27:00');
INSERT INTO public.stock_movements VALUES (2161, 12, 35, 2, 'sale', -1, 59, 'Sale INV-20261121-0010', 'sale', 1252, 1, '2026-11-21 06:57:00');
INSERT INTO public.stock_movements VALUES (2162, 7, 30, 2, 'sale', -3, 106, 'Sale INV-20261121-0010', 'sale', 1252, 1, '2026-11-21 06:57:00');
INSERT INTO public.stock_movements VALUES (2163, 4, 27, 2, 'sale', -1, 32, 'Sale INV-20261121-0010', 'sale', 1252, 1, '2026-11-21 06:57:00');
INSERT INTO public.stock_movements VALUES (2164, 6, 29, 2, 'sale', -1, 75, 'Sale INV-20261121-0011', 'sale', 1253, 1, '2026-11-21 08:58:00');
INSERT INTO public.stock_movements VALUES (2165, 18, 40, 2, 'sale', -1, 45, 'Sale INV-20261121-0012', 'sale', 1254, 1, '2026-11-21 09:33:00');
INSERT INTO public.stock_movements VALUES (2166, 9, 32, 2, 'sale', -4, 238, 'Sale INV-20261121-0013', 'sale', 1255, 1, '2026-11-21 15:04:00');
INSERT INTO public.stock_movements VALUES (2167, 2, 26, 2, 'sale', -2, 142, 'Sale INV-20261121-0013', 'sale', 1255, 1, '2026-11-21 15:04:00');
INSERT INTO public.stock_movements VALUES (2168, 1, 24, 2, 'sale', -4, 186, 'Sale INV-20261121-0013', 'sale', 1255, 1, '2026-11-21 15:04:00');
INSERT INTO public.stock_movements VALUES (2169, 2, 26, 2, 'sale', -2, 140, 'Sale INV-20261122-0010', 'sale', 1256, 1, '2026-11-22 09:16:00');
INSERT INTO public.stock_movements VALUES (2170, 12, 35, 2, 'sale', -1, 58, 'Sale INV-20261122-0010', 'sale', 1256, 1, '2026-11-22 09:16:00');
INSERT INTO public.stock_movements VALUES (2171, 7, 30, 2, 'sale', -3, 103, 'Sale INV-20261122-0011', 'sale', 1257, 1, '2026-11-22 09:22:00');
INSERT INTO public.stock_movements VALUES (2172, 6, 29, 2, 'sale', -1, 74, 'Sale INV-20261122-0012', 'sale', 1258, 1, '2026-11-22 09:27:00');
INSERT INTO public.stock_movements VALUES (2173, 18, 40, 2, 'sale', -1, 44, 'Sale INV-20261122-0012', 'sale', 1258, 1, '2026-11-22 09:27:00');
INSERT INTO public.stock_movements VALUES (2174, 20, 42, 2, 'sale', -1, 55, 'Sale INV-20261122-0012', 'sale', 1258, 1, '2026-11-22 09:27:00');
INSERT INTO public.stock_movements VALUES (2175, 10, 33, 2, 'sale', -3, 136, 'Sale INV-20261122-0013', 'sale', 1259, 1, '2026-11-22 11:28:00');
INSERT INTO public.stock_movements VALUES (2176, 9, 32, 2, 'sale', -4, 234, 'Sale INV-20261122-0013', 'sale', 1259, 1, '2026-11-22 11:28:00');
INSERT INTO public.stock_movements VALUES (2177, 1, 24, 2, 'sale', -3, 183, 'Sale INV-20261122-0014', 'sale', 1260, 1, '2026-11-22 14:37:00');
INSERT INTO public.stock_movements VALUES (2178, 4, 27, 2, 'sale', -1, 31, 'Sale INV-20261122-0015', 'sale', 1261, 1, '2026-11-22 15:17:00');
INSERT INTO public.stock_movements VALUES (2179, 14, 37, 2, 'sale', -1, 69, 'Sale INV-20261122-0015', 'sale', 1261, 1, '2026-11-22 15:17:00');
INSERT INTO public.stock_movements VALUES (2180, 6, 29, 2, 'sale', -2, 72, 'Sale INV-20261123-0010', 'sale', 1262, 1, '2026-11-23 04:34:00');
INSERT INTO public.stock_movements VALUES (2181, 10, 33, 2, 'sale', -4, 132, 'Sale INV-20261123-0011', 'sale', 1263, 1, '2026-11-23 05:08:00');
INSERT INTO public.stock_movements VALUES (2182, 4, 27, 2, 'sale', -1, 30, 'Sale INV-20261123-0011', 'sale', 1263, 1, '2026-11-23 05:08:00');
INSERT INTO public.stock_movements VALUES (2183, 14, 37, 2, 'sale', -1, 68, 'Sale INV-20261123-0011', 'sale', 1263, 1, '2026-11-23 05:08:00');
INSERT INTO public.stock_movements VALUES (2184, 1, 24, 2, 'sale', -4, 179, 'Sale INV-20261123-0012', 'sale', 1264, 1, '2026-11-23 06:16:00');
INSERT INTO public.stock_movements VALUES (2185, 8, 31, 2, 'sale', -1, 48, 'Sale INV-20261123-0012', 'sale', 1264, 1, '2026-11-23 06:16:00');
INSERT INTO public.stock_movements VALUES (2186, 7, 30, 2, 'sale', -3, 100, 'Sale INV-20261123-0013', 'sale', 1265, 1, '2026-11-23 06:26:00');
INSERT INTO public.stock_movements VALUES (2187, 20, 42, 2, 'sale', -1, 54, 'Sale INV-20261123-0014', 'sale', 1266, 1, '2026-11-23 10:49:00');
INSERT INTO public.stock_movements VALUES (2188, 15, 38, 2, 'sale', -1, 54, 'Sale INV-20261123-0014', 'sale', 1266, 1, '2026-11-23 10:49:00');
INSERT INTO public.stock_movements VALUES (2189, 9, 32, 2, 'sale', -5, 229, 'Sale INV-20261123-0015', 'sale', 1267, 1, '2026-11-23 13:51:00');
INSERT INTO public.stock_movements VALUES (2190, 2, 26, 2, 'sale', -3, 137, 'Sale INV-20261123-0016', 'sale', 1268, 1, '2026-11-23 15:27:00');
INSERT INTO public.stock_movements VALUES (2191, 18, 40, 2, 'sale', -1, 43, 'Sale INV-20261123-0017', 'sale', 1269, 1, '2026-11-23 15:35:00');
INSERT INTO public.stock_movements VALUES (2192, 12, 35, 2, 'sale', -2, 56, 'Sale INV-20261123-0017', 'sale', 1269, 1, '2026-11-23 15:35:00');
INSERT INTO public.stock_movements VALUES (2193, 9, 32, 2, 'sale', -5, 224, 'Sale INV-20261124-0011', 'sale', 1270, 1, '2026-11-24 04:40:00');
INSERT INTO public.stock_movements VALUES (2194, 4, 27, 2, 'sale', -1, 29, 'Sale INV-20261124-0012', 'sale', 1271, 1, '2026-11-24 07:43:00');
INSERT INTO public.stock_movements VALUES (2195, 12, 35, 2, 'sale', -1, 55, 'Sale INV-20261124-0013', 'sale', 1272, 1, '2026-11-24 07:48:00');
INSERT INTO public.stock_movements VALUES (2196, 2, 26, 2, 'sale', -3, 134, 'Sale INV-20261124-0014', 'sale', 1273, 1, '2026-11-24 07:51:00');
INSERT INTO public.stock_movements VALUES (2197, 14, 37, 2, 'sale', -1, 67, 'Sale INV-20261124-0014', 'sale', 1273, 1, '2026-11-24 07:51:00');
INSERT INTO public.stock_movements VALUES (2198, 20, 42, 2, 'sale', -1, 53, 'Sale INV-20261124-0015', 'sale', 1274, 1, '2026-11-24 08:41:00');
INSERT INTO public.stock_movements VALUES (2199, 6, 29, 2, 'sale', -1, 71, 'Sale INV-20261124-0015', 'sale', 1274, 1, '2026-11-24 08:41:00');
INSERT INTO public.stock_movements VALUES (2200, 7, 30, 2, 'sale', -3, 97, 'Sale INV-20261124-0015', 'sale', 1274, 1, '2026-11-24 08:41:00');
INSERT INTO public.stock_movements VALUES (2201, 10, 33, 2, 'sale', -3, 129, 'Sale INV-20261124-0016', 'sale', 1275, 1, '2026-11-24 09:01:00');
INSERT INTO public.stock_movements VALUES (2202, 18, 40, 2, 'sale', -1, 42, 'Sale INV-20261124-0017', 'sale', 1276, 1, '2026-11-24 11:14:00');
INSERT INTO public.stock_movements VALUES (2203, 1, 24, 2, 'sale', -4, 175, 'Sale INV-20261124-0017', 'sale', 1276, 1, '2026-11-24 11:14:00');
INSERT INTO public.stock_movements VALUES (2204, 8, 31, 2, 'sale', -1, 47, 'Sale INV-20261124-0018', 'sale', 1277, 1, '2026-11-24 13:58:00');
INSERT INTO public.stock_movements VALUES (2205, 8, 31, 2, 'sale', -1, 46, 'Sale INV-20261125-0007', 'sale', 1278, 1, '2026-11-25 04:13:00');
INSERT INTO public.stock_movements VALUES (2206, 15, 38, 2, 'sale', -1, 53, 'Sale INV-20261125-0007', 'sale', 1278, 1, '2026-11-25 04:13:00');
INSERT INTO public.stock_movements VALUES (2207, 6, 29, 2, 'sale', -2, 69, 'Sale INV-20261125-0007', 'sale', 1278, 1, '2026-11-25 04:13:00');
INSERT INTO public.stock_movements VALUES (2208, 2, 26, 2, 'sale', -3, 131, 'Sale INV-20261125-0008', 'sale', 1279, 1, '2026-11-25 09:51:00');
INSERT INTO public.stock_movements VALUES (2209, 10, 33, 2, 'sale', -3, 126, 'Sale INV-20261125-0009', 'sale', 1280, 1, '2026-11-25 10:03:00');
INSERT INTO public.stock_movements VALUES (2210, 12, 35, 2, 'sale', -1, 54, 'Sale INV-20261125-0009', 'sale', 1280, 1, '2026-11-25 10:03:00');
INSERT INTO public.stock_movements VALUES (2211, 1, 24, 2, 'sale', -4, 171, 'Sale INV-20261125-0010', 'sale', 1281, 1, '2026-11-25 11:11:00');
INSERT INTO public.stock_movements VALUES (2212, 14, 37, 2, 'sale', -1, 66, 'Sale INV-20261125-0010', 'sale', 1281, 1, '2026-11-25 11:11:00');
INSERT INTO public.stock_movements VALUES (2213, 7, 30, 2, 'sale', -3, 94, 'Sale INV-20261125-0011', 'sale', 1282, 1, '2026-11-25 12:17:00');
INSERT INTO public.stock_movements VALUES (2214, 9, 32, 2, 'sale', -5, 219, 'Sale INV-20261125-0012', 'sale', 1283, 1, '2026-11-25 13:31:00');
INSERT INTO public.stock_movements VALUES (2215, 18, 40, 2, 'sale', -1, 41, 'Sale INV-20261125-0012', 'sale', 1283, 1, '2026-11-25 13:31:00');
INSERT INTO public.stock_movements VALUES (2216, 20, 42, 2, 'sale', -1, 52, 'Sale INV-20261125-0013', 'sale', 1284, 1, '2026-11-25 14:27:00');
INSERT INTO public.stock_movements VALUES (2217, 8, 31, 2, 'sale', -1, 45, 'Sale INV-20261126-0009', 'sale', 1285, 1, '2026-11-26 04:07:00');
INSERT INTO public.stock_movements VALUES (2218, 7, 30, 2, 'sale', -3, 91, 'Sale INV-20261126-0010', 'sale', 1286, 1, '2026-11-26 04:09:00');
INSERT INTO public.stock_movements VALUES (2219, 4, 27, 2, 'sale', -1, 28, 'Sale INV-20261126-0011', 'sale', 1287, 1, '2026-11-26 05:09:00');
INSERT INTO public.stock_movements VALUES (2220, 9, 32, 2, 'sale', -5, 214, 'Sale INV-20261126-0011', 'sale', 1287, 1, '2026-11-26 05:09:00');
INSERT INTO public.stock_movements VALUES (2221, 1, 24, 2, 'sale', -4, 167, 'Sale INV-20261126-0012', 'sale', 1288, 1, '2026-11-26 05:40:00');
INSERT INTO public.stock_movements VALUES (2222, 6, 29, 2, 'sale', -2, 67, 'Sale INV-20261126-0013', 'sale', 1289, 1, '2026-11-26 07:28:00');
INSERT INTO public.stock_movements VALUES (2223, 10, 33, 2, 'sale', -4, 122, 'Sale INV-20261126-0014', 'sale', 1290, 1, '2026-11-26 09:46:00');
INSERT INTO public.stock_movements VALUES (2224, 12, 35, 2, 'sale', -2, 52, 'Sale INV-20261126-0014', 'sale', 1290, 1, '2026-11-26 09:46:00');
INSERT INTO public.stock_movements VALUES (2225, 2, 26, 2, 'sale', -2, 129, 'Sale INV-20261126-0015', 'sale', 1291, 1, '2026-11-26 11:47:00');
INSERT INTO public.stock_movements VALUES (2226, 14, 37, 2, 'sale', -1, 65, 'Sale INV-20261126-0015', 'sale', 1291, 1, '2026-11-26 11:47:00');
INSERT INTO public.stock_movements VALUES (2227, 20, 42, 2, 'sale', -1, 51, 'Sale INV-20261126-0015', 'sale', 1291, 1, '2026-11-26 11:47:00');
INSERT INTO public.stock_movements VALUES (2228, 18, 40, 2, 'sale', -1, 40, 'Sale INV-20261127-0010', 'sale', 1292, 1, '2026-11-27 04:55:00');
INSERT INTO public.stock_movements VALUES (2229, 2, 26, 2, 'sale', -3, 126, 'Sale INV-20261127-0011', 'sale', 1293, 1, '2026-11-27 05:13:00');
INSERT INTO public.stock_movements VALUES (2230, 14, 37, 2, 'sale', -1, 64, 'Sale INV-20261127-0012', 'sale', 1294, 1, '2026-11-27 05:48:00');
INSERT INTO public.stock_movements VALUES (2231, 10, 33, 2, 'sale', -4, 118, 'Sale INV-20261127-0012', 'sale', 1294, 1, '2026-11-27 05:48:00');
INSERT INTO public.stock_movements VALUES (2232, 8, 31, 2, 'sale', -1, 44, 'Sale INV-20261127-0013', 'sale', 1295, 1, '2026-11-27 07:11:00');
INSERT INTO public.stock_movements VALUES (2233, 4, 27, 2, 'sale', -1, 27, 'Sale INV-20261127-0014', 'sale', 1296, 1, '2026-11-27 10:51:00');
INSERT INTO public.stock_movements VALUES (2234, 12, 35, 2, 'sale', -2, 50, 'Sale INV-20261127-0015', 'sale', 1297, 1, '2026-11-27 11:59:00');
INSERT INTO public.stock_movements VALUES (2235, 15, 38, 2, 'sale', -1, 52, 'Sale INV-20261127-0016', 'sale', 1298, 1, '2026-11-27 12:34:00');
INSERT INTO public.stock_movements VALUES (2236, 7, 30, 2, 'sale', -3, 88, 'Sale INV-20261127-0017', 'sale', 1299, 1, '2026-11-27 13:29:00');
INSERT INTO public.stock_movements VALUES (2237, 9, 32, 2, 'sale', -5, 209, 'Sale INV-20261127-0018', 'sale', 1300, 1, '2026-11-27 15:26:00');
INSERT INTO public.stock_movements VALUES (2238, 1, 24, 2, 'sale', -4, 163, 'Sale INV-20261127-0018', 'sale', 1300, 1, '2026-11-27 15:26:00');
INSERT INTO public.stock_movements VALUES (2239, 6, 29, 2, 'sale', -1, 66, 'Sale INV-20261127-0018', 'sale', 1300, 1, '2026-11-27 15:26:00');
INSERT INTO public.stock_movements VALUES (2240, 1, 24, 2, 'sale', -4, 159, 'Sale INV-20261128-0008', 'sale', 1301, 1, '2026-11-28 04:07:00');
INSERT INTO public.stock_movements VALUES (2241, 14, 37, 2, 'sale', -1, 63, 'Sale INV-20261128-0009', 'sale', 1302, 1, '2026-11-28 05:21:00');
INSERT INTO public.stock_movements VALUES (2242, 18, 40, 2, 'sale', -1, 39, 'Sale INV-20261128-0010', 'sale', 1303, 1, '2026-11-28 07:04:00');
INSERT INTO public.stock_movements VALUES (2243, 2, 26, 2, 'sale', -2, 124, 'Sale INV-20261128-0011', 'sale', 1304, 1, '2026-11-28 08:15:00');
INSERT INTO public.stock_movements VALUES (2244, 10, 33, 2, 'sale', -2, 116, 'Sale INV-20261128-0012', 'sale', 1305, 1, '2026-11-28 08:18:00');
INSERT INTO public.stock_movements VALUES (2245, 6, 29, 2, 'sale', -1, 65, 'Sale INV-20261128-0013', 'sale', 1306, 1, '2026-11-28 10:31:00');
INSERT INTO public.stock_movements VALUES (2246, 13, 36, 2, 'sale', -1, 8, 'Sale INV-20261128-0013', 'sale', 1306, 1, '2026-11-28 10:31:00');
INSERT INTO public.stock_movements VALUES (2247, 12, 35, 2, 'sale', -1, 49, 'Sale INV-20261128-0014', 'sale', 1307, 1, '2026-11-28 12:52:00');
INSERT INTO public.stock_movements VALUES (2248, 8, 31, 2, 'sale', -1, 43, 'Sale INV-20261128-0015', 'sale', 1308, 1, '2026-11-28 14:38:00');
INSERT INTO public.stock_movements VALUES (2249, 9, 32, 2, 'sale', -4, 205, 'Sale INV-20261128-0015', 'sale', 1308, 1, '2026-11-28 14:38:00');
INSERT INTO public.stock_movements VALUES (2250, 20, 42, 2, 'sale', -1, 50, 'Sale INV-20261128-0015', 'sale', 1308, 1, '2026-11-28 14:38:00');
INSERT INTO public.stock_movements VALUES (2251, 7, 30, 2, 'sale', -2, 86, 'Sale INV-20261128-0016', 'sale', 1309, 1, '2026-11-28 15:26:00');
INSERT INTO public.stock_movements VALUES (2252, 6, 29, 2, 'sale', -1, 64, 'Sale INV-20261129-0011', 'sale', 1310, 1, '2026-11-29 05:19:00');
INSERT INTO public.stock_movements VALUES (2253, 12, 35, 2, 'sale', -1, 48, 'Sale INV-20261129-0011', 'sale', 1310, 1, '2026-11-29 05:19:00');
INSERT INTO public.stock_movements VALUES (2254, 9, 32, 2, 'sale', -4, 201, 'Sale INV-20261129-0012', 'sale', 1311, 1, '2026-11-29 06:01:00');
INSERT INTO public.stock_movements VALUES (2255, 15, 38, 2, 'sale', -1, 51, 'Sale INV-20261129-0012', 'sale', 1311, 1, '2026-11-29 06:01:00');
INSERT INTO public.stock_movements VALUES (2256, 18, 40, 2, 'sale', -1, 38, 'Sale INV-20261129-0012', 'sale', 1311, 1, '2026-11-29 06:01:00');
INSERT INTO public.stock_movements VALUES (2257, 20, 42, 2, 'sale', -1, 49, 'Sale INV-20261129-0013', 'sale', 1312, 1, '2026-11-29 07:43:00');
INSERT INTO public.stock_movements VALUES (2258, 1, 24, 2, 'sale', -3, 156, 'Sale INV-20261129-0014', 'sale', 1313, 1, '2026-11-29 09:49:00');
INSERT INTO public.stock_movements VALUES (2259, 2, 26, 2, 'sale', -2, 122, 'Sale INV-20261129-0015', 'sale', 1314, 1, '2026-11-29 10:10:00');
INSERT INTO public.stock_movements VALUES (2260, 8, 31, 2, 'sale', -1, 42, 'Sale INV-20261129-0016', 'sale', 1315, 1, '2026-11-29 14:56:00');
INSERT INTO public.stock_movements VALUES (2261, 13, 36, 2, 'sale', -1, 7, 'Sale INV-20261129-0017', 'sale', 1316, 1, '2026-11-29 15:03:00');
INSERT INTO public.stock_movements VALUES (2262, 7, 30, 2, 'sale', -2, 84, 'Sale INV-20261129-0018', 'sale', 1317, 1, '2026-11-29 15:11:00');
INSERT INTO public.stock_movements VALUES (2263, 10, 33, 2, 'sale', -3, 113, 'Sale INV-20261129-0019', 'sale', 1318, 1, '2026-11-29 15:47:00');
INSERT INTO public.stock_movements VALUES (2264, 9, 32, 2, 'sale', -5, 196, 'Sale INV-20261130-0009', 'sale', 1319, 1, '2026-11-30 04:30:00');
INSERT INTO public.stock_movements VALUES (2265, 20, 42, 2, 'sale', -1, 48, 'Sale INV-20261130-0009', 'sale', 1319, 1, '2026-11-30 04:30:00');
INSERT INTO public.stock_movements VALUES (2266, 2, 26, 2, 'sale', -3, 119, 'Sale INV-20261130-0009', 'sale', 1319, 1, '2026-11-30 04:30:00');
INSERT INTO public.stock_movements VALUES (2267, 10, 33, 2, 'sale', -3, 110, 'Sale INV-20261130-0010', 'sale', 1320, 1, '2026-11-30 04:46:00');
INSERT INTO public.stock_movements VALUES (2268, 18, 40, 2, 'sale', -1, 37, 'Sale INV-20261130-0011', 'sale', 1321, 1, '2026-11-30 05:03:00');
INSERT INTO public.stock_movements VALUES (2269, 14, 37, 2, 'sale', -1, 62, 'Sale INV-20261130-0012', 'sale', 1322, 1, '2026-11-30 08:14:00');
INSERT INTO public.stock_movements VALUES (2270, 8, 31, 2, 'sale', -1, 41, 'Sale INV-20261130-0013', 'sale', 1323, 1, '2026-11-30 08:17:00');
INSERT INTO public.stock_movements VALUES (2271, 6, 29, 2, 'sale', -2, 62, 'Sale INV-20261130-0013', 'sale', 1323, 1, '2026-11-30 08:17:00');
INSERT INTO public.stock_movements VALUES (2272, 1, 24, 2, 'sale', -4, 152, 'Sale INV-20261130-0014', 'sale', 1324, 1, '2026-11-30 10:03:00');
INSERT INTO public.stock_movements VALUES (2273, 7, 30, 2, 'sale', -3, 81, 'Sale INV-20261130-0015', 'sale', 1325, 1, '2026-11-30 10:14:00');
INSERT INTO public.stock_movements VALUES (2274, 12, 35, 2, 'sale', -1, 47, 'Sale INV-20261130-0016', 'sale', 1326, 1, '2026-11-30 10:32:00');
INSERT INTO public.stock_movements VALUES (2275, 15, 38, 2, 'sale', -1, 50, 'Sale INV-20261130-0017', 'sale', 1327, 1, '2026-11-30 15:15:00');
INSERT INTO public.stock_movements VALUES (2276, 10, 33, 2, 'sale', -4, 106, 'Sale INV-20261201-0011', 'sale', 1328, 1, '2026-12-01 05:25:00');
INSERT INTO public.stock_movements VALUES (2277, 14, 37, 2, 'sale', -1, 61, 'Sale INV-20261201-0012', 'sale', 1329, 1, '2026-12-01 05:52:00');
INSERT INTO public.stock_movements VALUES (2278, 2, 26, 2, 'sale', -3, 116, 'Sale INV-20261201-0012', 'sale', 1329, 1, '2026-12-01 05:52:00');
INSERT INTO public.stock_movements VALUES (2279, 12, 35, 2, 'sale', -1, 46, 'Sale INV-20261201-0012', 'sale', 1329, 1, '2026-12-01 05:52:00');
INSERT INTO public.stock_movements VALUES (2280, 9, 32, 2, 'sale', -5, 191, 'Sale INV-20261201-0013', 'sale', 1330, 1, '2026-12-01 06:14:00');
INSERT INTO public.stock_movements VALUES (2281, 7, 30, 2, 'sale', -3, 78, 'Sale INV-20261201-0014', 'sale', 1331, 1, '2026-12-01 08:04:00');
INSERT INTO public.stock_movements VALUES (2282, 6, 29, 2, 'sale', -2, 60, 'Sale INV-20261201-0014', 'sale', 1331, 1, '2026-12-01 08:04:00');
INSERT INTO public.stock_movements VALUES (2283, 8, 31, 2, 'sale', -1, 40, 'Sale INV-20261201-0014', 'sale', 1331, 1, '2026-12-01 08:04:00');
INSERT INTO public.stock_movements VALUES (2284, 4, 27, 2, 'sale', -1, 26, 'Sale INV-20261201-0015', 'sale', 1332, 1, '2026-12-01 12:15:00');
INSERT INTO public.stock_movements VALUES (2285, 1, 24, 2, 'sale', -4, 148, 'Sale INV-20261201-0016', 'sale', 1333, 1, '2026-12-01 12:54:00');
INSERT INTO public.stock_movements VALUES (2286, 12, 35, 2, 'sale', -1, 45, 'Sale INV-20261202-0010', 'sale', 1334, 1, '2026-12-02 04:12:00');
INSERT INTO public.stock_movements VALUES (2287, 7, 30, 2, 'sale', -3, 75, 'Sale INV-20261202-0011', 'sale', 1335, 1, '2026-12-02 04:16:00');
INSERT INTO public.stock_movements VALUES (2288, 6, 29, 2, 'sale', -2, 58, 'Sale INV-20261202-0012', 'sale', 1336, 1, '2026-12-02 04:32:00');
INSERT INTO public.stock_movements VALUES (2289, 18, 40, 2, 'sale', -1, 36, 'Sale INV-20261202-0012', 'sale', 1336, 1, '2026-12-02 04:32:00');
INSERT INTO public.stock_movements VALUES (2290, 14, 37, 2, 'sale', -1, 60, 'Sale INV-20261202-0013', 'sale', 1337, 1, '2026-12-02 04:36:00');
INSERT INTO public.stock_movements VALUES (2291, 10, 33, 2, 'sale', -3, 103, 'Sale INV-20261202-0014', 'sale', 1338, 1, '2026-12-02 09:17:00');
INSERT INTO public.stock_movements VALUES (2292, 9, 32, 2, 'sale', -5, 186, 'Sale INV-20261202-0015', 'sale', 1339, 1, '2026-12-02 09:21:00');
INSERT INTO public.stock_movements VALUES (2293, 1, 24, 2, 'sale', -4, 144, 'Sale INV-20261202-0015', 'sale', 1339, 1, '2026-12-02 09:21:00');
INSERT INTO public.stock_movements VALUES (2294, 20, 42, 2, 'sale', -1, 47, 'Sale INV-20261202-0016', 'sale', 1340, 1, '2026-12-02 10:22:00');
INSERT INTO public.stock_movements VALUES (2295, 2, 26, 2, 'sale', -3, 113, 'Sale INV-20261202-0016', 'sale', 1340, 1, '2026-12-02 10:22:00');
INSERT INTO public.stock_movements VALUES (2296, 8, 31, 2, 'sale', -1, 39, 'Sale INV-20261202-0016', 'sale', 1340, 1, '2026-12-02 10:22:00');
INSERT INTO public.stock_movements VALUES (2297, 4, 27, 2, 'sale', -1, 25, 'Sale INV-20261202-0017', 'sale', 1341, 1, '2026-12-02 14:36:00');
INSERT INTO public.stock_movements VALUES (2298, 6, 29, 2, 'sale', -2, 56, 'Sale INV-20261203-0008', 'sale', 1342, 1, '2026-12-03 05:37:00');
INSERT INTO public.stock_movements VALUES (2299, 7, 30, 2, 'sale', -3, 72, 'Sale INV-20261203-0008', 'sale', 1342, 1, '2026-12-03 05:37:00');
INSERT INTO public.stock_movements VALUES (2300, 2, 26, 2, 'sale', -2, 111, 'Sale INV-20261203-0008', 'sale', 1342, 1, '2026-12-03 05:37:00');
INSERT INTO public.stock_movements VALUES (2301, 10, 33, 2, 'sale', -3, 100, 'Sale INV-20261203-0009', 'sale', 1343, 1, '2026-12-03 06:34:00');
INSERT INTO public.stock_movements VALUES (2302, 1, 24, 2, 'sale', -4, 140, 'Sale INV-20261203-0010', 'sale', 1344, 1, '2026-12-03 08:56:00');
INSERT INTO public.stock_movements VALUES (2303, 20, 42, 2, 'sale', -1, 46, 'Sale INV-20261203-0011', 'sale', 1345, 1, '2026-12-03 11:10:00');
INSERT INTO public.stock_movements VALUES (2304, 8, 31, 2, 'sale', -1, 38, 'Sale INV-20261203-0012', 'sale', 1346, 1, '2026-12-03 11:36:00');
INSERT INTO public.stock_movements VALUES (2305, 15, 38, 2, 'sale', -1, 49, 'Sale INV-20261203-0013', 'sale', 1347, 1, '2026-12-03 12:54:00');
INSERT INTO public.stock_movements VALUES (2306, 12, 35, 2, 'sale', -1, 44, 'Sale INV-20261203-0013', 'sale', 1347, 1, '2026-12-03 12:54:00');
INSERT INTO public.stock_movements VALUES (2307, 18, 40, 2, 'sale', -1, 35, 'Sale INV-20261203-0014', 'sale', 1348, 1, '2026-12-03 13:44:00');
INSERT INTO public.stock_movements VALUES (2308, 4, 27, 2, 'sale', -1, 24, 'Sale INV-20261203-0014', 'sale', 1348, 1, '2026-12-03 13:44:00');
INSERT INTO public.stock_movements VALUES (2309, 14, 37, 2, 'sale', -1, 59, 'Sale INV-20261203-0015', 'sale', 1349, 1, '2026-12-03 13:59:00');
INSERT INTO public.stock_movements VALUES (2310, 9, 32, 2, 'sale', -5, 181, 'Sale INV-20261203-0016', 'sale', 1350, 1, '2026-12-03 14:58:00');
INSERT INTO public.stock_movements VALUES (2311, 4, 27, 2, 'sale', -1, 23, 'Sale INV-20261204-0013', 'sale', 1351, 1, '2026-12-04 07:47:00');
INSERT INTO public.stock_movements VALUES (2312, 18, 40, 2, 'sale', -1, 34, 'Sale INV-20261204-0014', 'sale', 1352, 1, '2026-12-04 09:22:00');
INSERT INTO public.stock_movements VALUES (2313, 2, 26, 2, 'sale', -2, 109, 'Sale INV-20261204-0014', 'sale', 1352, 1, '2026-12-04 09:22:00');
INSERT INTO public.stock_movements VALUES (2314, 9, 32, 2, 'sale', -5, 176, 'Sale INV-20261204-0014', 'sale', 1352, 1, '2026-12-04 09:22:00');
INSERT INTO public.stock_movements VALUES (2315, 20, 42, 2, 'sale', -1, 45, 'Sale INV-20261204-0015', 'sale', 1353, 1, '2026-12-04 09:40:00');
INSERT INTO public.stock_movements VALUES (2316, 10, 33, 2, 'sale', -3, 97, 'Sale INV-20261204-0015', 'sale', 1353, 1, '2026-12-04 09:40:00');
INSERT INTO public.stock_movements VALUES (2317, 7, 30, 2, 'sale', -3, 69, 'Sale INV-20261204-0015', 'sale', 1353, 1, '2026-12-04 09:40:00');
INSERT INTO public.stock_movements VALUES (2318, 14, 37, 2, 'sale', -1, 58, 'Sale INV-20261204-0016', 'sale', 1354, 1, '2026-12-04 10:08:00');
INSERT INTO public.stock_movements VALUES (2319, 1, 24, 2, 'sale', -4, 136, 'Sale INV-20261204-0016', 'sale', 1354, 1, '2026-12-04 10:08:00');
INSERT INTO public.stock_movements VALUES (2320, 6, 29, 2, 'sale', -2, 54, 'Sale INV-20261204-0017', 'sale', 1355, 1, '2026-12-04 10:43:00');
INSERT INTO public.stock_movements VALUES (2321, 12, 35, 2, 'sale', -1, 43, 'Sale INV-20261204-0018', 'sale', 1356, 1, '2026-12-04 10:55:00');
INSERT INTO public.stock_movements VALUES (2322, 8, 31, 2, 'sale', -1, 37, 'Sale INV-20261204-0019', 'sale', 1357, 1, '2026-12-04 14:49:00');
INSERT INTO public.stock_movements VALUES (2323, 20, 42, 2, 'sale', -1, 44, 'Sale INV-20261205-0008', 'sale', 1358, 1, '2026-12-05 05:33:00');
INSERT INTO public.stock_movements VALUES (2324, 4, 27, 2, 'sale', -1, 22, 'Sale INV-20261205-0008', 'sale', 1358, 1, '2026-12-05 05:33:00');
INSERT INTO public.stock_movements VALUES (2325, 1, 24, 2, 'sale', -4, 132, 'Sale INV-20261205-0009', 'sale', 1359, 1, '2026-12-05 06:14:00');
INSERT INTO public.stock_movements VALUES (2326, 2, 26, 2, 'sale', -2, 107, 'Sale INV-20261205-0009', 'sale', 1359, 1, '2026-12-05 06:14:00');
INSERT INTO public.stock_movements VALUES (2327, 7, 30, 2, 'sale', -2, 67, 'Sale INV-20261205-0010', 'sale', 1360, 1, '2026-12-05 07:23:00');
INSERT INTO public.stock_movements VALUES (2328, 6, 29, 2, 'sale', -1, 53, 'Sale INV-20261205-0011', 'sale', 1361, 1, '2026-12-05 08:02:00');
INSERT INTO public.stock_movements VALUES (2329, 12, 35, 2, 'sale', -1, 42, 'Sale INV-20261205-0011', 'sale', 1361, 1, '2026-12-05 08:02:00');
INSERT INTO public.stock_movements VALUES (2330, 9, 32, 2, 'sale', -4, 172, 'Sale INV-20261205-0012', 'sale', 1362, 1, '2026-12-05 09:27:00');
INSERT INTO public.stock_movements VALUES (2331, 14, 37, 2, 'sale', -1, 57, 'Sale INV-20261205-0012', 'sale', 1362, 1, '2026-12-05 09:27:00');
INSERT INTO public.stock_movements VALUES (2332, 10, 33, 2, 'sale', -2, 95, 'Sale INV-20261205-0013', 'sale', 1363, 1, '2026-12-05 09:41:00');
INSERT INTO public.stock_movements VALUES (2333, 8, 31, 2, 'sale', -1, 36, 'Sale INV-20261205-0013', 'sale', 1363, 1, '2026-12-05 09:41:00');
INSERT INTO public.stock_movements VALUES (2334, 1, 24, 2, 'sale', -3, 129, 'Sale INV-20261206-0009', 'sale', 1364, 1, '2026-12-06 04:31:00');
INSERT INTO public.stock_movements VALUES (2335, 6, 29, 2, 'sale', -1, 52, 'Sale INV-20261206-0010', 'sale', 1365, 1, '2026-12-06 05:31:00');
INSERT INTO public.stock_movements VALUES (2336, 4, 27, 2, 'sale', -1, 21, 'Sale INV-20261206-0010', 'sale', 1365, 1, '2026-12-06 05:31:00');
INSERT INTO public.stock_movements VALUES (2337, 9, 32, 2, 'sale', -4, 168, 'Sale INV-20261206-0011', 'sale', 1366, 1, '2026-12-06 06:14:00');
INSERT INTO public.stock_movements VALUES (2338, 2, 26, 2, 'sale', -2, 105, 'Sale INV-20261206-0011', 'sale', 1366, 1, '2026-12-06 06:14:00');
INSERT INTO public.stock_movements VALUES (2339, 8, 31, 2, 'sale', -1, 35, 'Sale INV-20261206-0012', 'sale', 1367, 1, '2026-12-06 07:08:00');
INSERT INTO public.stock_movements VALUES (2340, 7, 30, 2, 'sale', -2, 65, 'Sale INV-20261206-0013', 'sale', 1368, 1, '2026-12-06 07:36:00');
INSERT INTO public.stock_movements VALUES (2341, 12, 35, 2, 'sale', -1, 41, 'Sale INV-20261206-0013', 'sale', 1368, 1, '2026-12-06 07:36:00');
INSERT INTO public.stock_movements VALUES (2342, 20, 42, 2, 'sale', -1, 43, 'Sale INV-20261206-0014', 'sale', 1369, 1, '2026-12-06 08:24:00');
INSERT INTO public.stock_movements VALUES (2343, 10, 33, 2, 'sale', -3, 92, 'Sale INV-20261206-0015', 'sale', 1370, 1, '2026-12-06 10:46:00');
INSERT INTO public.stock_movements VALUES (2344, 15, 38, 2, 'sale', -1, 48, 'Sale INV-20261206-0015', 'sale', 1370, 1, '2026-12-06 10:46:00');
INSERT INTO public.stock_movements VALUES (2345, 13, 36, 2, 'sale', -1, 6, 'Sale INV-20261206-0016', 'sale', 1371, 1, '2026-12-06 13:56:00');
INSERT INTO public.stock_movements VALUES (2346, 18, 40, 2, 'sale', -1, 33, 'Sale INV-20261206-0017', 'sale', 1372, 1, '2026-12-06 16:00:00');
INSERT INTO public.stock_movements VALUES (2347, 14, 37, 2, 'sale', -1, 56, 'Sale INV-20261206-0017', 'sale', 1372, 1, '2026-12-06 16:00:00');
INSERT INTO public.stock_movements VALUES (2349, 9, 32, 2, 'sale', -5, 163, 'Sale INV-20261207-0009', 'sale', 1373, 1, '2026-12-07 06:16:00');
INSERT INTO public.stock_movements VALUES (2350, 6, 29, 2, 'sale', -1, 51, 'Sale INV-20261207-0009', 'sale', 1373, 1, '2026-12-07 06:16:00');
INSERT INTO public.stock_movements VALUES (2351, 1, 24, 2, 'sale', -4, 125, 'Sale INV-20261207-0010', 'sale', 1374, 1, '2026-12-07 11:08:00');
INSERT INTO public.stock_movements VALUES (2352, 18, 40, 2, 'sale', -1, 32, 'Sale INV-20261207-0010', 'sale', 1374, 1, '2026-12-07 11:08:00');
INSERT INTO public.stock_movements VALUES (2353, 7, 30, 2, 'sale', -3, 56, 'Sale INV-20261207-0010', 'sale', 1374, 1, '2026-12-07 11:08:00');
INSERT INTO public.stock_movements VALUES (2354, 10, 33, 2, 'sale', -3, 89, 'Sale INV-20261207-0011', 'sale', 1375, 1, '2026-12-07 11:27:00');
INSERT INTO public.stock_movements VALUES (2355, 14, 37, 2, 'sale', -1, 55, 'Sale INV-20261207-0012', 'sale', 1376, 1, '2026-12-07 14:33:00');
INSERT INTO public.stock_movements VALUES (2356, 8, 31, 2, 'sale', -1, 34, 'Sale INV-20261207-0012', 'sale', 1376, 1, '2026-12-07 14:33:00');
INSERT INTO public.stock_movements VALUES (2357, 2, 26, 2, 'sale', -2, 103, 'Sale INV-20261207-0013', 'sale', 1377, 1, '2026-12-07 15:40:00');
INSERT INTO public.stock_movements VALUES (2358, 12, 35, 2, 'sale', -1, 40, 'Sale INV-20261207-0013', 'sale', 1377, 1, '2026-12-07 15:40:00');
INSERT INTO public.stock_movements VALUES (2359, 20, 42, 2, 'sale', -1, 42, 'Sale INV-20261207-0013', 'sale', 1377, 1, '2026-12-07 15:40:00');
INSERT INTO public.stock_movements VALUES (2360, 6, 29, 2, 'sale', -2, 49, 'Sale INV-20261208-0011', 'sale', 1378, 1, '2026-12-08 04:28:00');
INSERT INTO public.stock_movements VALUES (2361, 18, 40, 2, 'sale', -1, 31, 'Sale INV-20261208-0012', 'sale', 1379, 1, '2026-12-08 07:51:00');
INSERT INTO public.stock_movements VALUES (2362, 4, 27, 2, 'sale', -1, 20, 'Sale INV-20261208-0012', 'sale', 1379, 1, '2026-12-08 07:51:00');
INSERT INTO public.stock_movements VALUES (2363, 12, 35, 2, 'sale', -2, 38, 'Sale INV-20261208-0012', 'sale', 1379, 1, '2026-12-08 07:51:00');
INSERT INTO public.stock_movements VALUES (2364, 9, 32, 2, 'sale', -5, 158, 'Sale INV-20261208-0013', 'sale', 1380, 1, '2026-12-08 07:57:00');
INSERT INTO public.stock_movements VALUES (2365, 14, 37, 2, 'sale', -1, 54, 'Sale INV-20261208-0014', 'sale', 1381, 1, '2026-12-08 10:42:00');
INSERT INTO public.stock_movements VALUES (2366, 1, 24, 2, 'sale', -4, 121, 'Sale INV-20261208-0014', 'sale', 1381, 1, '2026-12-08 10:42:00');
INSERT INTO public.stock_movements VALUES (2367, 7, 30, 2, 'sale', -3, 53, 'Sale INV-20261208-0014', 'sale', 1381, 1, '2026-12-08 10:42:00');
INSERT INTO public.stock_movements VALUES (2368, 10, 33, 2, 'sale', -4, 85, 'Sale INV-20261208-0015', 'sale', 1382, 1, '2026-12-08 12:22:00');
INSERT INTO public.stock_movements VALUES (2369, 2, 26, 2, 'sale', -2, 101, 'Sale INV-20261208-0016', 'sale', 1383, 1, '2026-12-08 14:30:00');
INSERT INTO public.stock_movements VALUES (2370, 15, 38, 2, 'sale', -1, 47, 'Sale INV-20261208-0017', 'sale', 1384, 1, '2026-12-08 15:39:00');
INSERT INTO public.stock_movements VALUES (2371, 8, 31, 2, 'sale', -1, 33, 'Sale INV-20261208-0017', 'sale', 1384, 1, '2026-12-08 15:39:00');
INSERT INTO public.stock_movements VALUES (2372, 9, 32, 2, 'sale', -5, 153, 'Sale INV-20261209-0006', 'sale', 1385, 1, '2026-12-09 06:01:00');
INSERT INTO public.stock_movements VALUES (2373, 1, 24, 2, 'sale', -4, 117, 'Sale INV-20261209-0007', 'sale', 1386, 1, '2026-12-09 07:39:00');
INSERT INTO public.stock_movements VALUES (2374, 6, 29, 2, 'sale', -1, 48, 'Sale INV-20261209-0007', 'sale', 1386, 1, '2026-12-09 07:39:00');
INSERT INTO public.stock_movements VALUES (2375, 14, 37, 2, 'sale', -1, 53, 'Sale INV-20261209-0007', 'sale', 1386, 1, '2026-12-09 07:39:00');
INSERT INTO public.stock_movements VALUES (2376, 15, 38, 2, 'sale', -1, 46, 'Sale INV-20261209-0008', 'sale', 1387, 1, '2026-12-09 07:52:00');
INSERT INTO public.stock_movements VALUES (2377, 2, 26, 2, 'sale', -3, 98, 'Sale INV-20261209-0009', 'sale', 1388, 1, '2026-12-09 09:27:00');
INSERT INTO public.stock_movements VALUES (2378, 10, 33, 2, 'sale', -3, 82, 'Sale INV-20261209-0010', 'sale', 1389, 1, '2026-12-09 11:27:00');
INSERT INTO public.stock_movements VALUES (2379, 12, 35, 2, 'sale', -1, 37, 'Sale INV-20261209-0010', 'sale', 1389, 1, '2026-12-09 11:27:00');
INSERT INTO public.stock_movements VALUES (2380, 7, 30, 2, 'sale', -3, 50, 'Sale INV-20261209-0010', 'sale', 1389, 1, '2026-12-09 11:27:00');
INSERT INTO public.stock_movements VALUES (2381, 8, 31, 2, 'sale', -1, 32, 'Sale INV-20261209-0011', 'sale', 1390, 1, '2026-12-09 13:20:00');
INSERT INTO public.stock_movements VALUES (2382, 4, 27, 2, 'sale', -1, 19, 'Sale INV-20261209-0012', 'sale', 1391, 1, '2026-12-09 15:26:00');
INSERT INTO public.stock_movements VALUES (2383, 20, 42, 2, 'sale', -1, 41, 'Sale INV-20261209-0012', 'sale', 1391, 1, '2026-12-09 15:26:00');
INSERT INTO public.stock_movements VALUES (2384, 4, 27, 2, 'sale', -1, 18, 'Sale INV-20261210-0009', 'sale', 1392, 1, '2026-12-10 04:24:00');
INSERT INTO public.stock_movements VALUES (2385, 1, 24, 2, 'sale', -4, 113, 'Sale INV-20261210-0009', 'sale', 1392, 1, '2026-12-10 04:24:00');
INSERT INTO public.stock_movements VALUES (2386, 8, 31, 2, 'sale', -1, 31, 'Sale INV-20261210-0009', 'sale', 1392, 1, '2026-12-10 04:24:00');
INSERT INTO public.stock_movements VALUES (2387, 6, 29, 2, 'sale', -1, 47, 'Sale INV-20261210-0010', 'sale', 1393, 1, '2026-12-10 05:43:00');
INSERT INTO public.stock_movements VALUES (2388, 18, 40, 2, 'sale', -1, 30, 'Sale INV-20261210-0010', 'sale', 1393, 1, '2026-12-10 05:43:00');
INSERT INTO public.stock_movements VALUES (2389, 10, 33, 2, 'sale', -3, 79, 'Sale INV-20261210-0011', 'sale', 1394, 1, '2026-12-10 07:33:00');
INSERT INTO public.stock_movements VALUES (2390, 12, 35, 2, 'sale', -1, 36, 'Sale INV-20261210-0012', 'sale', 1395, 1, '2026-12-10 07:44:00');
INSERT INTO public.stock_movements VALUES (2391, 9, 32, 2, 'sale', -5, 148, 'Sale INV-20261210-0013', 'sale', 1396, 1, '2026-12-10 12:56:00');
INSERT INTO public.stock_movements VALUES (2392, 2, 26, 2, 'sale', -3, 95, 'Sale INV-20261210-0014', 'sale', 1397, 1, '2026-12-10 14:52:00');
INSERT INTO public.stock_movements VALUES (2393, 14, 37, 2, 'sale', -1, 52, 'Sale INV-20261210-0014', 'sale', 1397, 1, '2026-12-10 14:52:00');
INSERT INTO public.stock_movements VALUES (2394, 7, 30, 2, 'sale', -3, 47, 'Sale INV-20261210-0015', 'sale', 1398, 1, '2026-12-10 15:10:00');
INSERT INTO public.stock_movements VALUES (2395, 9, 32, 2, 'sale', -5, 143, 'Sale INV-20261211-0010', 'sale', 1399, 1, '2026-12-11 04:31:00');
INSERT INTO public.stock_movements VALUES (2396, 7, 30, 2, 'sale', -3, 44, 'Sale INV-20261211-0010', 'sale', 1399, 1, '2026-12-11 04:31:00');
INSERT INTO public.stock_movements VALUES (2397, 14, 37, 2, 'sale', -1, 51, 'Sale INV-20261211-0010', 'sale', 1399, 1, '2026-12-11 04:31:00');
INSERT INTO public.stock_movements VALUES (2398, 8, 31, 2, 'sale', -1, 30, 'Sale INV-20261211-0011', 'sale', 1400, 1, '2026-12-11 05:34:00');
INSERT INTO public.stock_movements VALUES (2399, 18, 40, 2, 'sale', -1, 29, 'Sale INV-20261211-0012', 'sale', 1401, 1, '2026-12-11 06:38:00');
INSERT INTO public.stock_movements VALUES (2400, 6, 29, 2, 'sale', -2, 45, 'Sale INV-20261211-0012', 'sale', 1401, 1, '2026-12-11 06:38:00');
INSERT INTO public.stock_movements VALUES (2401, 4, 27, 2, 'sale', -1, 17, 'Sale INV-20261211-0012', 'sale', 1401, 1, '2026-12-11 06:38:00');
INSERT INTO public.stock_movements VALUES (2402, 12, 35, 2, 'sale', -1, 35, 'Sale INV-20261211-0013', 'sale', 1402, 1, '2026-12-11 07:57:00');
INSERT INTO public.stock_movements VALUES (2403, 10, 33, 2, 'sale', -4, 75, 'Sale INV-20261211-0014', 'sale', 1403, 1, '2026-12-11 07:59:00');
INSERT INTO public.stock_movements VALUES (2404, 1, 24, 2, 'sale', -4, 109, 'Sale INV-20261211-0014', 'sale', 1403, 1, '2026-12-11 07:59:00');
INSERT INTO public.stock_movements VALUES (2405, 2, 26, 2, 'sale', -3, 92, 'Sale INV-20261211-0015', 'sale', 1404, 1, '2026-12-11 08:02:00');
INSERT INTO public.stock_movements VALUES (2406, 12, 35, 2, 'sale', -1, 34, 'Sale INV-20261212-0012', 'sale', 1405, 1, '2026-12-12 06:25:00');
INSERT INTO public.stock_movements VALUES (2407, 2, 26, 2, 'sale', -2, 90, 'Sale INV-20261212-0013', 'sale', 1406, 1, '2026-12-12 07:08:00');
INSERT INTO public.stock_movements VALUES (2408, 7, 30, 2, 'sale', -2, 42, 'Sale INV-20261212-0013', 'sale', 1406, 1, '2026-12-12 07:08:00');
INSERT INTO public.stock_movements VALUES (2409, 15, 38, 2, 'sale', -1, 45, 'Sale INV-20261212-0014', 'sale', 1407, 1, '2026-12-12 07:53:00');
INSERT INTO public.stock_movements VALUES (2410, 1, 24, 2, 'sale', -3, 106, 'Sale INV-20261212-0015', 'sale', 1408, 1, '2026-12-12 09:10:00');
INSERT INTO public.stock_movements VALUES (2411, 8, 31, 2, 'sale', -1, 29, 'Sale INV-20261212-0015', 'sale', 1408, 1, '2026-12-12 09:10:00');
INSERT INTO public.stock_movements VALUES (2412, 14, 37, 2, 'sale', -1, 50, 'Sale INV-20261212-0015', 'sale', 1408, 1, '2026-12-12 09:10:00');
INSERT INTO public.stock_movements VALUES (2413, 9, 32, 2, 'sale', -4, 139, 'Sale INV-20261212-0016', 'sale', 1409, 1, '2026-12-12 12:04:00');
INSERT INTO public.stock_movements VALUES (2414, 6, 29, 2, 'sale', -1, 44, 'Sale INV-20261212-0016', 'sale', 1409, 1, '2026-12-12 12:04:00');
INSERT INTO public.stock_movements VALUES (2415, 10, 33, 2, 'sale', -2, 73, 'Sale INV-20261212-0016', 'sale', 1409, 1, '2026-12-12 12:04:00');
INSERT INTO public.stock_movements VALUES (2416, 18, 40, 2, 'sale', -1, 28, 'Sale INV-20261212-0017', 'sale', 1410, 1, '2026-12-12 14:06:00');
INSERT INTO public.stock_movements VALUES (2417, 9, 32, 2, 'sale', -4, 135, 'Sale INV-20261213-0009', 'sale', 1411, 1, '2026-12-13 05:59:00');
INSERT INTO public.stock_movements VALUES (2418, 12, 35, 2, 'sale', -1, 33, 'Sale INV-20261213-0009', 'sale', 1411, 1, '2026-12-13 05:59:00');
INSERT INTO public.stock_movements VALUES (2419, 6, 29, 2, 'sale', -1, 43, 'Sale INV-20261213-0010', 'sale', 1412, 1, '2026-12-13 06:19:00');
INSERT INTO public.stock_movements VALUES (2420, 10, 33, 2, 'sale', -3, 70, 'Sale INV-20261213-0011', 'sale', 1413, 1, '2026-12-13 09:58:00');
INSERT INTO public.stock_movements VALUES (2421, 8, 31, 2, 'sale', -1, 28, 'Sale INV-20261213-0012', 'sale', 1414, 1, '2026-12-13 12:11:00');
INSERT INTO public.stock_movements VALUES (2422, 7, 30, 2, 'sale', -3, 39, 'Sale INV-20261213-0012', 'sale', 1414, 1, '2026-12-13 12:11:00');
INSERT INTO public.stock_movements VALUES (2423, 2, 26, 2, 'sale', -2, 88, 'Sale INV-20261213-0013', 'sale', 1415, 1, '2026-12-13 13:22:00');
INSERT INTO public.stock_movements VALUES (2424, 1, 24, 2, 'sale', -4, 102, 'Sale INV-20261213-0014', 'sale', 1416, 1, '2026-12-13 14:04:00');
INSERT INTO public.stock_movements VALUES (2425, 13, 36, 2, 'sale', -1, 5, 'Sale INV-20261213-0014', 'sale', 1416, 1, '2026-12-13 14:04:00');
INSERT INTO public.stock_movements VALUES (2426, 18, 40, 2, 'sale', -1, 27, 'Sale INV-20261213-0015', 'sale', 1417, 1, '2026-12-13 14:41:00');
INSERT INTO public.stock_movements VALUES (2427, 7, 30, 2, 'sale', -3, 36, 'Sale INV-20261214-0009', 'sale', 1418, 1, '2026-12-14 05:55:00');
INSERT INTO public.stock_movements VALUES (2429, 12, 35, 2, 'sale', -1, 32, 'Sale INV-20261214-0010', 'sale', 1419, 1, '2026-12-14 06:27:00');
INSERT INTO public.stock_movements VALUES (2430, 2, 26, 2, 'sale', -2, 86, 'Sale INV-20261214-0011', 'sale', 1420, 1, '2026-12-14 06:44:00');
INSERT INTO public.stock_movements VALUES (2431, 1, 24, 2, 'sale', -4, 98, 'Sale INV-20261214-0012', 'sale', 1421, 1, '2026-12-14 09:33:00');
INSERT INTO public.stock_movements VALUES (2432, 6, 29, 2, 'sale', -1, 42, 'Sale INV-20261214-0012', 'sale', 1421, 1, '2026-12-14 09:33:00');
INSERT INTO public.stock_movements VALUES (2433, 8, 31, 2, 'sale', -1, 27, 'Sale INV-20261214-0013', 'sale', 1422, 1, '2026-12-14 11:12:00');
INSERT INTO public.stock_movements VALUES (2434, 20, 42, 2, 'sale', -1, 40, 'Sale INV-20261214-0013', 'sale', 1422, 1, '2026-12-14 11:12:00');
INSERT INTO public.stock_movements VALUES (2435, 18, 40, 2, 'sale', -1, 26, 'Sale INV-20261214-0013', 'sale', 1422, 1, '2026-12-14 11:12:00');
INSERT INTO public.stock_movements VALUES (2436, 10, 33, 2, 'sale', -4, 66, 'Sale INV-20261214-0014', 'sale', 1423, 1, '2026-12-14 11:24:00');
INSERT INTO public.stock_movements VALUES (2437, 9, 32, 2, 'sale', -5, 130, 'Sale INV-20261214-0015', 'sale', 1424, 1, '2026-12-14 14:11:00');
INSERT INTO public.stock_movements VALUES (2438, 14, 37, 2, 'sale', -1, 37, 'Sale INV-20261214-0016', 'sale', 1425, 1, '2026-12-14 15:28:00');
INSERT INTO public.stock_movements VALUES (2439, 4, 27, 2, 'sale', -1, 16, 'Sale INV-20261214-0016', 'sale', 1425, 1, '2026-12-14 15:28:00');
INSERT INTO public.stock_movements VALUES (2440, 9, 32, 2, 'sale', -5, 125, 'Sale INV-20261215-0009', 'sale', 1426, 1, '2026-12-15 06:40:00');
INSERT INTO public.stock_movements VALUES (2441, 8, 31, 2, 'sale', -1, 26, 'Sale INV-20261215-0009', 'sale', 1426, 1, '2026-12-15 06:40:00');
INSERT INTO public.stock_movements VALUES (2442, 6, 29, 2, 'sale', -1, 41, 'Sale INV-20261215-0009', 'sale', 1426, 1, '2026-12-15 06:40:00');
INSERT INTO public.stock_movements VALUES (2443, 10, 33, 2, 'sale', -3, 63, 'Sale INV-20261215-0010', 'sale', 1427, 1, '2026-12-15 09:23:00');
INSERT INTO public.stock_movements VALUES (2444, 14, 37, 2, 'sale', -1, 36, 'Sale INV-20261215-0011', 'sale', 1428, 1, '2026-12-15 09:25:00');
INSERT INTO public.stock_movements VALUES (2445, 4, 27, 2, 'sale', -1, 15, 'Sale INV-20261215-0012', 'sale', 1429, 1, '2026-12-15 10:10:00');
INSERT INTO public.stock_movements VALUES (2446, 2, 26, 2, 'sale', -3, 83, 'Sale INV-20261215-0013', 'sale', 1430, 1, '2026-12-15 13:34:00');
INSERT INTO public.stock_movements VALUES (2447, 7, 30, 2, 'sale', -3, 33, 'Sale INV-20261215-0014', 'sale', 1431, 1, '2026-12-15 15:18:00');
INSERT INTO public.stock_movements VALUES (2448, 18, 40, 2, 'sale', -1, 25, 'Sale INV-20261215-0014', 'sale', 1431, 1, '2026-12-15 15:18:00');
INSERT INTO public.stock_movements VALUES (2449, 12, 35, 2, 'sale', -1, 31, 'Sale INV-20261215-0014', 'sale', 1431, 1, '2026-12-15 15:18:00');
INSERT INTO public.stock_movements VALUES (2450, 1, 24, 2, 'sale', -4, 94, 'Sale INV-20261215-0015', 'sale', 1432, 1, '2026-12-15 15:20:00');
INSERT INTO public.stock_movements VALUES (2451, 1, 24, 2, 'sale', -4, 90, 'Sale INV-20261216-0012', 'sale', 1433, 1, '2026-12-16 07:30:00');
INSERT INTO public.stock_movements VALUES (2452, 10, 33, 2, 'sale', -3, 60, 'Sale INV-20261216-0012', 'sale', 1433, 1, '2026-12-16 07:30:00');
INSERT INTO public.stock_movements VALUES (2453, 8, 31, 2, 'sale', -1, 25, 'Sale INV-20261216-0013', 'sale', 1434, 1, '2026-12-16 07:39:00');
INSERT INTO public.stock_movements VALUES (2454, 2, 26, 2, 'sale', -3, 80, 'Sale INV-20261216-0013', 'sale', 1434, 1, '2026-12-16 07:39:00');
INSERT INTO public.stock_movements VALUES (2455, 6, 29, 2, 'sale', -1, 40, 'Sale INV-20261216-0014', 'sale', 1435, 1, '2026-12-16 11:32:00');
INSERT INTO public.stock_movements VALUES (2456, 14, 37, 2, 'sale', -1, 35, 'Sale INV-20261216-0014', 'sale', 1435, 1, '2026-12-16 11:32:00');
INSERT INTO public.stock_movements VALUES (2457, 9, 32, 2, 'sale', -5, 120, 'Sale INV-20261216-0014', 'sale', 1435, 1, '2026-12-16 11:32:00');
INSERT INTO public.stock_movements VALUES (2458, 7, 30, 2, 'sale', -3, 30, 'Sale INV-20261216-0015', 'sale', 1436, 1, '2026-12-16 15:04:00');
INSERT INTO public.stock_movements VALUES (2459, 13, 36, 2, 'sale', -1, 4, 'Sale INV-20261216-0015', 'sale', 1436, 1, '2026-12-16 15:04:00');
INSERT INTO public.stock_movements VALUES (2460, 12, 35, 2, 'sale', -1, 30, 'Sale INV-20261216-0015', 'sale', 1436, 1, '2026-12-16 15:04:00');


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.suppliers VALUES (1, 'Al-Shifa Pharma Distributors', 'Imran Qureshi', '0300-0000001', 'alshifa@example.com', 'Lahore', true, '2026-12-17 14:28:49.063632');
INSERT INTO public.suppliers VALUES (2, 'MediLink Wholesale', 'Sadia Rehman', '0300-0000002', 'medilink@example.com', 'Lahore', true, '2026-12-17 14:28:49.065128');
INSERT INTO public.suppliers VALUES (3, 'CityCare Traders', 'Bilal Ahmed', '0300-0000003', 'citycare@example.com', 'Faisalabad', true, '2026-12-17 14:28:49.06634');


--
-- Data for Name: temperature_records; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES (1, 'Mustafa', 'mustafa', NULL, NULL, 'scrypt:32768:8:1$WCJTKOgkbHpTVBsE$cf9f52adaaf251030995240fbd8af48eb84264fe88b963bbc9610afbe00a40827f6e5775cb724228dc142a3f04b117deff7fe096caa3c7291af9bade00387b43', 1, 1, true, true, 0, NULL, NULL, '2026-12-17 14:28:48.954501');
INSERT INTO public.users VALUES (2, 'Alizeh', 'alizeh', NULL, NULL, 'scrypt:32768:8:1$KSYIRkgi4KxUDycX$ea98016404a105fdb44c2f416cb88effe6d271e0476904fbc3faeb3d36bdc2ec6fe3783460da0a073e406e45ea5485bd81bbd43701d11c463c1aa7926afbe2b0', 3, 1, true, true, 0, NULL, NULL, '2026-12-17 14:28:49.028408');


--
-- Name: activity_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.activity_logs_id_seq', 1, false);


--
-- Name: batches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.batches_id_seq', 42, true);


--
-- Name: branches_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.branches_id_seq', 2, true);


--
-- Name: cashier_shifts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cashier_shifts_id_seq', 1, false);


--
-- Name: categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.categories_id_seq', 9, true);


--
-- Name: customers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customers_id_seq', 3, true);


--
-- Name: expenses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expenses_id_seq', 6, true);


--
-- Name: login_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.login_logs_id_seq', 1, false);


--
-- Name: loyalty_transactions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.loyalty_transactions_id_seq', 360, true);


--
-- Name: medicines_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.medicines_id_seq', 20, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 28, true);


--
-- Name: purchase_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.purchase_items_id_seq', 42, true);


--
-- Name: purchases_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.purchases_id_seq', 6, true);


--
-- Name: returns_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.returns_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: sale_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sale_items_id_seq', 2414, true);


--
-- Name: sales_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.sales_id_seq', 1436, true);


--
-- Name: stock_movements_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stock_movements_id_seq', 2460, true);


--
-- Name: suppliers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.suppliers_id_seq', 3, true);


--
-- Name: temperature_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.temperature_records_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: activity_logs activity_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_pkey PRIMARY KEY (id);


--
-- Name: batches batches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches
    ADD CONSTRAINT batches_pkey PRIMARY KEY (id);


--
-- Name: branches branches_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_name_key UNIQUE (name);


--
-- Name: branches branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_pkey PRIMARY KEY (id);


--
-- Name: cashier_shifts cashier_shifts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cashier_shifts
    ADD CONSTRAINT cashier_shifts_pkey PRIMARY KEY (id);


--
-- Name: categories categories_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_name_key UNIQUE (name);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: login_logs login_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_logs
    ADD CONSTRAINT login_logs_pkey PRIMARY KEY (id);


--
-- Name: loyalty_transactions loyalty_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_pkey PRIMARY KEY (id);


--
-- Name: medicines medicines_barcode_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT medicines_barcode_key UNIQUE (barcode);


--
-- Name: medicines medicines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT medicines_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_code_key UNIQUE (code);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: purchase_items purchase_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT purchase_items_pkey PRIMARY KEY (id);


--
-- Name: purchases purchases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_pkey PRIMARY KEY (id);


--
-- Name: purchases purchases_purchase_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_purchase_number_key UNIQUE (purchase_number);


--
-- Name: returns returns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.returns
    ADD CONSTRAINT returns_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: sale_items sale_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT sale_items_pkey PRIMARY KEY (id);


--
-- Name: sales sales_invoice_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_invoice_number_key UNIQUE (invoice_number);


--
-- Name: sales sales_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_pkey PRIMARY KEY (id);


--
-- Name: sales sales_receipt_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_receipt_token_key UNIQUE (receipt_token);


--
-- Name: sales sales_request_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_request_id_key UNIQUE (request_id);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (key);


--
-- Name: stock_movements stock_movements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_name_key UNIQUE (name);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: temperature_records temperature_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temperature_records
    ADD CONSTRAINT temperature_records_pkey PRIMARY KEY (id);


--
-- Name: batches uq_batch_per_branch; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches
    ADD CONSTRAINT uq_batch_per_branch UNIQUE (medicine_id, branch_id, batch_number);


--
-- Name: medicines uq_medicine_identity; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT uq_medicine_identity UNIQUE (name, strength, pack_size);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: ux_loyalty_one_per_sale; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_loyalty_one_per_sale ON public.loyalty_transactions USING btree (sale_id, type) WHERE ((type)::text = ANY ((ARRAY['earned'::character varying, 'redeemed'::character varying])::text[]));


--
-- Name: activity_logs activity_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.activity_logs
    ADD CONSTRAINT activity_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: batches batches_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches
    ADD CONSTRAINT batches_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: batches batches_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches
    ADD CONSTRAINT batches_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: batches batches_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.batches
    ADD CONSTRAINT batches_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: cashier_shifts cashier_shifts_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cashier_shifts
    ADD CONSTRAINT cashier_shifts_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: cashier_shifts cashier_shifts_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cashier_shifts
    ADD CONSTRAINT cashier_shifts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: expenses expenses_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: expenses expenses_created_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_created_by_id_fkey FOREIGN KEY (created_by_id) REFERENCES public.users(id);


--
-- Name: login_logs login_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login_logs
    ADD CONSTRAINT login_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: loyalty_transactions loyalty_transactions_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: loyalty_transactions loyalty_transactions_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: loyalty_transactions loyalty_transactions_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sales(id);


--
-- Name: loyalty_transactions loyalty_transactions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loyalty_transactions
    ADD CONSTRAINT loyalty_transactions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: medicines medicines_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medicines
    ADD CONSTRAINT medicines_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: purchase_items purchase_items_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT purchase_items_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.batches(id);


--
-- Name: purchase_items purchase_items_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT purchase_items_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: purchase_items purchase_items_purchase_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_items
    ADD CONSTRAINT purchase_items_purchase_id_fkey FOREIGN KEY (purchase_id) REFERENCES public.purchases(id);


--
-- Name: purchases purchases_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: purchases purchases_created_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_created_by_id_fkey FOREIGN KEY (created_by_id) REFERENCES public.users(id);


--
-- Name: purchases purchases_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchases
    ADD CONSTRAINT purchases_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: returns returns_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.returns
    ADD CONSTRAINT returns_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sales(id);


--
-- Name: returns returns_sale_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.returns
    ADD CONSTRAINT returns_sale_item_id_fkey FOREIGN KEY (sale_item_id) REFERENCES public.sale_items(id);


--
-- Name: returns returns_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.returns
    ADD CONSTRAINT returns_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: role_permissions role_permissions_permission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_permission_id_fkey FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: sale_items sale_items_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT sale_items_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.batches(id);


--
-- Name: sale_items sale_items_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT sale_items_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: sale_items sale_items_sale_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_items
    ADD CONSTRAINT sale_items_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES public.sales(id);


--
-- Name: sales sales_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: sales sales_cashier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES public.users(id);


--
-- Name: sales sales_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales
    ADD CONSTRAINT sales_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: stock_movements stock_movements_batch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES public.batches(id);


--
-- Name: stock_movements stock_movements_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: stock_movements stock_movements_medicine_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_medicine_id_fkey FOREIGN KEY (medicine_id) REFERENCES public.medicines(id);


--
-- Name: stock_movements stock_movements_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stock_movements
    ADD CONSTRAINT stock_movements_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: temperature_records temperature_records_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temperature_records
    ADD CONSTRAINT temperature_records_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: temperature_records temperature_records_recorded_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.temperature_records
    ADD CONSTRAINT temperature_records_recorded_by_id_fkey FOREIGN KEY (recorded_by_id) REFERENCES public.users(id);


--
-- Name: users users_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- PostgreSQL database dump complete
--


ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.login_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cashier_shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.temperature_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sale_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stock_movements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.returns ENABLE ROW LEVEL SECURITY;
